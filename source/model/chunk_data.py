import os
import glob
import json
import numpy as np
import librosa


# =====================
# Configuration
# =====================

DATA_DIR = "Data"
OUTPUT_DIR = "numpy_chunks"

CHUNK_SIZE = 5000
MAX_SAMPLES = 50000   # None = all samples

SAMPLE_RATE = 44100
N_FFT = 4096
HOP_LENGTH = 512
N_MELS = 256
TARGET_FRAMES = 200


# =====================
# Audio processing
# =====================

def create_mel_spectrogram(wav_path):
    """Convert wav file into fixed-size mel spectrogram."""

    audio, _ = librosa.load(
        wav_path,
        sr=SAMPLE_RATE
    )

    mel = librosa.feature.melspectrogram(
        y=audio,
        sr=SAMPLE_RATE,
        n_fft=N_FFT,
        hop_length=HOP_LENGTH,
        n_mels=N_MELS
    )

    mel = librosa.power_to_db(
        mel,
        ref=np.max
    )

    # Pad or crop time dimension
    if mel.shape[1] < TARGET_FRAMES:
        padding = TARGET_FRAMES - mel.shape[1]
        mel = np.pad(
            mel,
            ((0, 0), (0, padding)),
            constant_values=-80
        )
    else:
        mel = mel[:, :TARGET_FRAMES]

    return mel.astype(np.float32)


# =====================
# JSON handling
# =====================

def load_json(path):
    """
    Loads JSON files even if extra text exists after the first object.
    """

    with open(path) as file:
        text = file.read()

    try:
        return json.loads(text)

    except json.JSONDecodeError:
        return json.JSONDecoder().raw_decode(text)[0]


def get_wav_path(json_path):
    """
    Converts:
        example_operator.json

    into:
        example_operator.wav
    """

    return json_path[:-5] + ".wav"


# =====================
# Parameter schema
# =====================

def get_parameter_schema(json_path):
    """
    Reads parameter names and types directly from JSON.
    """

    patch = load_json(json_path)["patch"]

    continuous = []
    categorical = []

    for name, value in patch.items():

        if "normalized" in value:
            continuous.append(name)

        if "class" in value:
            categorical.append(name)

    return continuous, categorical


def extract_parameters(patch, continuous_names, categorical_names):
    """
    Extract labels for training.
    """

    continuous_values = [
        patch[name]["normalized"]
        for name in continuous_names
    ]

    categorical_values = [
        int(patch[name]["class"])
        for name in categorical_names
    ]

    return continuous_values, categorical_values


# =====================
# Dataset saving
# =====================

def save_chunk(
    output_dir,
    chunk_index,
    mel_samples,
    continuous_labels,
    categorical_labels
):
    """
    Save one chunk and return number of samples saved.
    """

    filename = os.path.join(
        output_dir,
        f"chunk_{chunk_index:03d}.npz"
    )

    np.savez_compressed(
        filename,
        X=np.stack(mel_samples),
        Y_continuous=np.array(
            continuous_labels,
            dtype=np.float32
        ),
        Y_categorical=np.array(
            categorical_labels,
            dtype=np.int64
        )
    )

    print(
        f"Saved {filename}: "
        f"{len(mel_samples)} samples"
    )


# =====================
# Main dataset builder
# =====================

def build_dataset():

    os.makedirs(
        OUTPUT_DIR,
        exist_ok=True
    )

    json_files = sorted(
        glob.glob(
            os.path.join(
                DATA_DIR,
                "*_operator.json"
            )
        )
    )

    if MAX_SAMPLES:
        json_files = json_files[:MAX_SAMPLES]


    print(
        f"Found {len(json_files)} JSON files"
    )


    continuous_names, categorical_names = (
        get_parameter_schema(json_files[0])
    )

    print("\nContinuous parameters:")
    print(continuous_names)

    print("\nCategorical parameters:")
    print(categorical_names)


    mel_samples = []
    continuous_labels = []
    categorical_labels = []

    category_max = np.zeros(
        len(categorical_names),
        dtype=np.int64
    )

    chunk_index = 0
    total_saved = 0


    for index, json_path in enumerate(json_files):

        wav_path = get_wav_path(json_path)

        if not os.path.exists(wav_path):
            continue


        try:
            data = load_json(json_path)

            mel = create_mel_spectrogram(
                wav_path
            )

            cont, cat = extract_parameters(
                data["patch"],
                continuous_names,
                categorical_names
            )

        except Exception as error:

            print(
                f"Skipping {json_path}: {error}"
            )
            continue


        mel_samples.append(mel)
        continuous_labels.append(cont)
        categorical_labels.append(cat)


        if len(cat) > 0:
            category_max = np.maximum(
                category_max,
                cat
            )


        if len(mel_samples) >= CHUNK_SIZE:

            save_chunk(
                OUTPUT_DIR,
                chunk_index,
                mel_samples,
                continuous_labels,
                categorical_labels
            )

            total_saved += len(mel_samples)

            chunk_index += 1

            mel_samples = []
            continuous_labels = []
            categorical_labels = []


        if (index + 1) % 2000 == 0:
            print(
                f"Processed {index + 1}/{len(json_files)}"
            )


    # save remaining samples
    if len(mel_samples) > 0:

        save_chunk(
            OUTPUT_DIR,
            chunk_index,
            mel_samples,
            continuous_labels,
            categorical_labels
        )

        total_saved += len(mel_samples)


    schema = {
        "continuous": continuous_names,
        "categorical": categorical_names,
        "category_sizes": (
            category_max + 1
        ).tolist()
    }


    with open(
        os.path.join(
            OUTPUT_DIR,
            "schema.json"
        ),
        "w"
    ) as file:

        json.dump(
            schema,
            file,
            indent=4
        )


    print("\nFinished")
    print(f"Total samples: {total_saved}")
    print(
        "Category sizes:",
        schema["category_sizes"]
    )


if __name__ == "__main__":
    build_dataset()

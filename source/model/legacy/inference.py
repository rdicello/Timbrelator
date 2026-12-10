import sys
import json
import librosa
import numpy as np

original_path = None
iteration_path = None
current_parameters = None
candidate_parameters = None
current_error = None 

def get_mel(path, start=0, end=None):

    audio, sr = librosa.load(
        path,
        sr=44100,
        mono=True,
        offset=start / 1000,
        duration=None if end is None else (end - start) / 1000
    )

    mel = librosa.feature.melspectrogram(
        y=audio,
        sr=sr,
        n_fft=4096,
        hop_length=512,
        n_mels=256
    )

    mel = librosa.power_to_db(
        mel,
        ref=np.max
    )

    if mel.shape[1] < 200:
        mel = np.pad(
            mel,
            ((0, 0), (0, 200 - mel.shape[1])),
            constant_values=-80
        )
    else:
        mel = mel[:, :200]

    mel = (mel.astype(np.float32) + 80) / 80
    mel = np.clip(mel, 0, 1)

    return mel

for line in sys.stdin:

    data = json.loads(line)

   

    if data["type"] == "analyze":

        
        
        path = data["path"]
        original_path = path
        start = data["start"]
        end = data["end"]



        audio, sr = librosa.load(
            path,
            sr=44100,
            mono=True,
            offset=start / 1000,
            duration=(end - start) / 1000
        )

        # print("LOAD:", time.perf_counter() - t, flush=True)

        # t = time.perf_counter()

        mel = librosa.feature.melspectrogram(
            y=audio,
            sr=sr,
            n_fft=4096,
            hop_length=512,
            n_mels=256
        )

        # print("LOAD:", time.perf_counter() - t, flush=True)

        print("Loading:", path, flush=True)
        print("Selection:", start, end, flush=True)

        # t = time.perf_counter()

        audio, sr = librosa.load(
            path,
            sr=44100,
            mono=True,
            offset=start / 1000,
            duration=(end - start) / 1000
        )

        print("Samples:", len(audio), flush=True)
        # print("AUDIO:", time.perf_counter() - t, flush=True)


        # t = time.perf_counter()

        mel = librosa.feature.melspectrogram(
            y=audio,
            sr=sr,
            n_fft=4096,
            hop_length=512,
            n_mels=256
        )
        # print("MEL", time.perf_counter() - t, flush=True)

        print("Mel shape:", mel.shape, flush=True)


        #t = time.perf_counter()

        mel = librosa.power_to_db(
            mel,
            ref=np.max
        )

        #print("POWER TO DB:", time.perf_counter() - t, flush=True)
        if mel.shape[1] < 200:
            padding = 200 - mel.shape[1]

            mel = np.pad(
                mel,
                ((0, 0), (0, padding)),
                constant_values=-80
            )
        else:
            mel = mel[:, :200]

        print("Mel shape:", mel.shape, flush=True)

        mel = (mel.astype(np.float32) + 80) / 80
        mel = np.clip(mel, 0, 1)

        print("Normalized mel:", mel.min(), mel.max(), flush=True)


        import torch

        x = torch.from_numpy(mel).unsqueeze(0).unsqueeze(0)

        print("Model input:", x.shape, flush=True)

        from model import SynthCNN
        from pathlib import Path
        MODEL_PATH = Path(__file__).parent / "best.pth"
        checkpoint = torch.load(
            MODEL_PATH,
            map_location="cpu"
        )

        schema = checkpoint["schema"]

        model = SynthCNN(
            len(schema["continuous"]),
            schema["category_sizes"]
        )

        model.load_state_dict(
            checkpoint["model"]
        )

        model.eval()

        print("Model loaded", flush=True)


        with torch.no_grad():
            continuous, categories = model(x)

        continuous = continuous[0].numpy()

        predicted_categories = [
            torch.argmax(category, dim=1).item()
            for category in categories
        ]

        print("Continuous:", continuous, flush=True)
        print("Categories:", predicted_categories, flush=True)


        result = {}

        for name, value in zip(
            schema["continuous"],
            continuous
        ):
            result[name] = value.item()

        for name, value in zip(
            schema["categorical"],
            predicted_categories
        ):
            result[name] = value

        print(
            json.dumps(result),
            flush=True
        )

        current_parameters = result.copy();


        # YOUR EXISTING MODEL CODE GOES HERE

    elif data["type"] == "refineIteration":

        iteration_path = data["path"]

        original_mel = get_mel(
            original_path,
            start,
            end
        )

        iteration_mel = get_mel(
            iteration_path
        )

        difference = original_mel - iteration_mel

        error = np.mean(difference ** 2)


        print(
            "Iteration error:",
            error,
            flush=True
        )
        if current_error is None:

            current_error = error

            print(
                "INITIAL ERROR:",
                current_error,
                flush=True
            )

        else:

            if error < current_error:

                current_parameters = candidate_parameters.copy()
                current_error = error

                print(
                    "CANDIDATE ACCEPTED — BEST ERROR:",
                    current_error,
                    flush=True
                )

            else:

                print(
                    "CANDIDATE REJECTED — BEST ERROR:",
                    current_error,
                    flush=True
                )
            
        candidate_parameters = current_parameters.copy()

        # Continuous parameters
        for name in schema["continuous"]:

            candidate_parameters[name] += np.random.normal(0, 0.01)

            candidate_parameters[name] = np.clip(
                candidate_parameters[name],
                0,
                1
            )

        # Categorical parameters
        for name, size in zip(
            schema["categorical"],
            schema["category_sizes"]
        ):

            if np.random.random() < 0.1:
                candidate_parameters[name] = np.random.randint(
                    0,
                    size
                )

        print(
            json.dumps(candidate_parameters),
            flush=True
        )

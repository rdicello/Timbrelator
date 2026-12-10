# Timbrelator v0.1 beta

**Turn any sound into an Ableton Operator patch.**

**Dataset: 1,034,260 generated Operator patches** (899,774 + 134,486), each saved as audio plus the settings that made it.

Timbrelator is a Max for Live device. Drop in a sample, and a trained neural network estimates the Operator settings that recreate it. It then generates a set of variations you can morph through with a single macro.

![Timbrelator device in Ableton Live](docs/screenshot.png)

**[Watch the demo video](https://www.youtube.com/watch?v=QD_cjUnXIac)**

Built as my capstone project (EP-491) at Berklee College of Music. Working title: *Audio Recreator*.

## Download

Download **`Timbrelator.Beta.v0.1.amxd`** from the [latest release](https://github.com/rdicello/Timbrelator/releases/latest), or get it on [Gumroad](https://rjhj.gumroad.com/l/timbrelator).

## Requirements

- Ableton Live **Suite 12.4.16 or newer** (needs Max for Live and Operator)
- macOS (tested). Windows is untested.
- Audio formats: **WAV, AIFF, FLAC**

## Setup

1. Drag `Timbrelator.Beta.v0.1.amxd` onto any track in your Live set.
2. Drag an audio file onto the Upload area, or click it to browse.
3. Select up to **2 seconds** of the sample. Single notes and one-shots work best.
4. Press **Play** to preview your selection.
5. Set Patches, Chaos and Category Factor, then click **Generate**. A new track with Operator appears.
6. Tip: move Timbrelator onto the new Operator track so you can see the changes as you dial.

## Controls

| Control | What it does |
|---|---|
| **Upload** | Drag an audio file in, or click to browse. |
| **Patch** | A macro that morphs smoothly between the generated patches. Automate it for evolving sounds. |
| **Patches** | How many variations to generate. |
| **Chaos** | How far the variations stray from the original sound. |
| **Category Factor** | How often the switched settings (waveforms, transpose, coarse tuning) change between variations. Turn it down for smoother morphing. |

## What it controls

Timbrelator sets 20 Operator parameters.

- **16 continuous:** Tone, Time, Amp Envelope (attack, decay, sustain, release), Osc-B Fine, Osc-B Level, Osc-B Feedback, Osc-B Envelope (attack, decay, sustain, release), Pitch Envelope Amount, LFO Amount and LFO Rate.
- **4 switched:** Transpose (7 options), Osc-A Wave (21), Osc-B Wave (21) and Osc-B Coarse (7).

## How it works

1. **Training data:** a Max for Live device randomized Operator and recorded each result, saving the audio and the settings that made it. 1,034,260 patches were generated in total, across two collections (899,774 + 134,486).
2. **Picture of the sound:** each sample is turned into a mel spectrogram, an image of which frequencies are loud over time.
3. **Learning:** a convolutional neural network (CNN) learned to predict the Operator settings from those images.
4. **In the device:** your sample goes through the same steps, the network predicts the settings, and Timbrelator builds variations around that prediction.

The model was trained in PyTorch, then exported to ONNX so it runs inside Live through Node for Max. No Python or other installs are needed.

## Results

![Training and validation loss](source/model/training_history.png)

Validation loss fell from 3.18 to 2.39, with the best result at epoch 63. After that it rose slightly while training loss kept falling, a sign of overfitting, so the device uses the epoch-63 checkpoint.

The model captures the general character of a sound, but the match isn't exact. The main reasons, covered in the capstone presentation:

- Predicting each setting directly (regression) doesn't account for different settings that sound the same.
- The model never hears its own result, so it can't correct itself.
- It was trained only on Operator's own sounds, not on outside recordings.

## Known limitations (beta)

- No MP3 yet. Convert to WAV first.
- Ableton Pack samples are copy-protected and can't be read. Select the clip and press **Cmd-J** (Consolidate) to make a readable copy.
- Results are an approximation. Operator can't reproduce every sound.

## Documentation

- [Capstone Presentation](docs/Timbrelator%20-%20Capstone%20Presentation.pdf): the vision, why Operator and Max for Live, the data pipeline, the network design, results and next steps.

## Source code

> **Just want to use Timbrelator?** You don't need anything in this section. Download the `.amxd` from the [latest release](https://github.com/rdicello/Timbrelator/releases/latest) and drag it into Live. This section is for people who want to read or rebuild the code.

```
source/
  max/            Max for Live device (editable, unfrozen), patches and Live API scripts
  onnx-bridge/    Node for Max code: audio decoding, spectrogram, ONNX inference, bundler
  model/          PyTorch model, training notebook, dataset builder, ONNX export and checks
  model/legacy/   The original Python inference scripts, replaced by onnx-bridge
```

- **`source/max/Timbrelator.amxd`** is the editable version of the device. To use it, put the built `timbrelator_onnx.js` next to it, open it in Live, then freeze.
- **`source/onnx-bridge/`** builds `timbrelator_onnx.js`, a single file with the model and ONNX Runtime embedded, so the frozen device needs no installs. Run `npm install` then `node build_bundle.js`. The build expects the trained model (`timbre_fp16w.onnx`, not included) and `timbre_schema.json` in the folder above it.
- **`source/model/`** has the CNN (`model.py`), the dataset builder (`chunk_data.py`), the training notebook (`train.ipynb`) and the scripts that export the model to ONNX and check the export matches PyTorch.
- **`source/model/legacy/`** is the first version, which ran the model in Python. It was replaced so the device could be shared without a Python install.

Trained weights and the training dataset aren't included.

## License

© 2026 RJ DiCello. Free to use in your music, commercial or not. Please don't redistribute, resell or rebrand the device. The source code is here to read and learn from, not to reuse in other products.

Includes ONNX Runtime (MIT License). See THIRD_PARTY_NOTICES.txt in the [release](https://github.com/rdicello/Timbrelator/releases/latest).
Not affiliated with or endorsed by Ableton or Cycling '74.

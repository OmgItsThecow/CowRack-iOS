[English](README.md) | [Español](README.es.md)

# CowRack Modular Synth for iOS

Native iOS **Eurorack modular synthesizer** built with **SwiftUI**, **AVAudioEngine**, and **CoreMIDI** — the iOS port of [CowRack](https://github.com/OmgItsThecow/CowRack), following the same XcodeGen + unsigned `.ipa` CI structure as [CowDrums-iOS](https://github.com/OmgItsThecow/CowDrums-iOS).

## Features
- **Real-time Modular DSP Engine (`AVAudioEngine` + `AVAudioSourceNode`)**: Low-latency float audio graph with soft-clipping master output and background audio support.
- **19 Core Eurorack Modules**:
  - **I/O**: `OUT`, `MIDI` (CoreMIDI input)
  - **Clocks & Sequencers**: `CLOCK`, `SEQ:STEP`, `EUCLID`
  - **Sources & Synths**: `VCO`, `SUPERSAW` (7-saw + sub), `FM:OP` (2-op FM), `PLUCK` (Karplus-Strong), `NOISE`
  - **Utilities & Modulation**: `LFO`, `ENV` (ADSR), `VCF` (resonant ladder filter), `VCA`
  - **Effects & Mixers**: `FX:DLY1`, `FX:RVB1`, `FX:DIST`, `MIX:4`
  - **Meters**: `SCOPE` (live OLED oscilloscope)
- **Interactive Patching**: Tap any output/input jack to patch or unpatch color-coded cables.
- **5 Factory Racks**: *Acid 303 Squelch*, *Berlin Supersaw*, *Ambient Pluck*, *FM Electro Bass*, and *CoreMIDI Lead*.
- **On-Screen Mini Keyboard & CoreMIDI**: Play notes directly from touch or any connected hardware/virtual MIDI controller.

## Downloads & Supported Platforms
- **Latest Release**: [`v1.0.3`](https://github.com/OmgItsThecow/CowRack-iOS/releases/latest)
- **Artifact**: Unsigned `CowRack-v*.ipa` (iOS 16.0+, iPhone & iPad)
- **Install**: Sideload with **AltStore**, **SideStore**, **Sideloadly**, or **TrollStore**.

## Build & Install

### Automated Builds (GitHub Actions)
Every push to `main` builds an unsigned `.ipa` on `macos-latest` (`build-ios.yml`) and publishes it to [**Releases**](https://github.com/OmgItsThecow/CowRack-iOS/releases/latest).

### Local Build (macOS)
```bash
brew install xcodegen
xcodegen generate
open CowRack.xcodeproj
```
Requires Xcode 16+, Swift 5.9, and iOS 16.0+ deployment target.

## Part of the Cow Music Suite
Explore the rest of the suite at [omgitsthecow.github.io](https://omgitsthecow.github.io).

## License
Copyright (C) 2026 **OmgItsThecow** — Licensed under the **GNU General Public License v3.0 (GPL-3.0)**. See [`LICENSE`](LICENSE).

[English](README.md) | [Español](README.es.md)

# CowRack Modular Synth para iOS

**Sintetizador modular Eurorack** nativo para iOS construido con **SwiftUI**, **AVAudioEngine** y **CoreMIDI**: la versión para iOS de [CowRack](https://github.com/OmgItsThecow/CowRack), siguiendo la misma estructura de CI con XcodeGen y `.ipa` sin firmar que [CowDrums-iOS](https://github.com/OmgItsThecow/CowDrums-iOS).

## Características
- **Motor DSP modular en tiempo real (`AVAudioEngine` + `AVAudioSourceNode`)**: Gráfico de audio en coma flotante de baja latencia con salida maestra de *soft clipping* y soporte de audio en segundo plano.
- **19 módulos Eurorack principales**:
  - **E/S**: `OUT`, `MIDI` (entrada CoreMIDI)
  - **Relojes y secuenciadores**: `CLOCK`, `SEQ:STEP`, `EUCLID`
  - **Fuentes y sintetizadores**: `VCO`, `SUPERSAW` (7 dientes de sierra + sub), `FM:OP` (FM de 2 operadores), `PLUCK` (Karplus-Strong), `NOISE`
  - **Utilidades y modulación**: `LFO`, `ENV` (ADSR), `VCF` (filtro escalera resonante), `VCA`
  - **Efectos y mezcladores**: `FX:DLY1`, `FX:RVB1`, `FX:DIST`, `MIX:4`
  - **Medidores**: `SCOPE` (osciloscopio OLED en vivo)
- **Patcheo interactivo**: Toca cualquier conector de salida o entrada para conectar o desconectar cables codificados por color.
- **5 racks de fábrica**: *Acid 303 Squelch*, *Berlin Supersaw*, *Ambient Pluck*, *FM Electro Bass* y *CoreMIDI Lead*.
- **Mini teclado en pantalla y CoreMIDI**: Toca notas directamente con la pantalla táctil o con cualquier controlador MIDI físico o virtual conectado.

## Descargas y plataformas compatibles
- **Última versión**: [`v1.0.3`](https://github.com/OmgItsThecow/CowRack-iOS/releases/latest)
- **Artefacto**: `CowRack-v*.ipa` sin firmar (iOS 16.0+, iPhone y iPad)
- **Instalación**: Instala mediante *sideload* con **AltStore**, **SideStore**, **Sideloadly** o **TrollStore**.

## Compilación e instalación

### Compilaciones automatizadas (GitHub Actions)
Cada *push* a `main` compila un `.ipa` sin firmar en `macos-latest` (`build-ios.yml`) y lo publica en [**Releases**](https://github.com/OmgItsThecow/CowRack-iOS/releases/latest).

### Compilación local (macOS)
```bash
brew install xcodegen
xcodegen generate
open CowRack.xcodeproj
```
Requiere Xcode 16+, Swift 5.9 y destino de implementación iOS 16.0+.

## Parte de Cow Music Suite
Explora el resto de la suite en [omgitsthecow.github.io](https://omgitsthecow.github.io).

## Licencia
Copyright (C) 2026 **OmgItsThecow** — Licenciado bajo la **GNU General Public License v3.0 (GPL-3.0)**. Consulta [`LICENSE`](LICENSE).

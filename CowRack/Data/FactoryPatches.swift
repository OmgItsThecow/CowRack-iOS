import Foundation

enum FactoryPatches {
    static let all: [RackPatch] = [
        acid303,
        berlinSupersaw,
        ambientPluck,
        fmElectroBass,
        midiPolyVoice
    ]

    static let acid303: RackPatch = {
        let clk = ModuleInstance(id: "clk", type: .clock, row: 0, slotIndex: 0, params: ["bpm": 0.50, "swing": 0.08, "div": 0.5])
        let seq = ModuleInstance(id: "seq", type: .seqStep, row: 0, slotIndex: 1, params: [
            "s1": 0.28, "s2": 0.28, "s3": 0.48, "s4": 0.28,
            "s5": 0.62, "s6": 0.48, "s7": 0.35, "s8": 0.28, "gate": 0.52
        ])
        let vco = ModuleInstance(id: "vco", type: .vco, row: 0, slotIndex: 2, params: ["freq": 0.28, "wave": 0.35, "pw": 0.5, "fmAmt": 0.0])
        let env = ModuleInstance(id: "env", type: .env, row: 0, slotIndex: 3, params: ["a": 0.01, "d": 0.24, "s": 0.15, "r": 0.18])
        let vcf = ModuleInstance(id: "vcf", type: .vcf, row: 1, slotIndex: 0, params: ["cutoff": 0.26, "res": 0.68, "cvAmt": 0.72, "mode": 0.0])
        let vca = ModuleInstance(id: "vca", type: .vca, row: 1, slotIndex: 1, params: ["gain": 0.85, "bias": 0.0])
        let dly = ModuleInstance(id: "dly", type: .fxDelay, row: 1, slotIndex: 2, params: ["time": 0.32, "fb": 0.42, "mix": 0.28])
        let out = ModuleInstance(id: "out", type: .out, row: 1, slotIndex: 3, params: ["volume": 0.72, "drive": 0.22])

        return RackPatch(
            id: "factory-acid-303",
            name: "Acid 303 Squelch",
            description: "Classic resonant saw bassline sequenced by SEQ:STEP with stereo delay.",
            rowCount: 2,
            modules: [clk, seq, vco, env, vcf, vca, dly, out],
            cables: [
                PatchCable(fromModuleId: "clk", fromPortId: "clk", toModuleId: "seq", toPortId: "clk", colorIndex: 1),
                PatchCable(fromModuleId: "seq", fromPortId: "cv", toModuleId: "vco", toPortId: "pitch", colorIndex: 4),
                PatchCable(fromModuleId: "seq", fromPortId: "gate", toModuleId: "env", toPortId: "gate", colorIndex: 5),
                PatchCable(fromModuleId: "vco", fromPortId: "out", toModuleId: "vcf", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "env", fromPortId: "out", toModuleId: "vcf", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vcf", fromPortId: "out", toModuleId: "vca", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "env", fromPortId: "out", toModuleId: "vca", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vca", fromPortId: "out", toModuleId: "dly", toPortId: "in", colorIndex: 2),
                PatchCable(fromModuleId: "dly", fromPortId: "out", toModuleId: "out", toPortId: "inL", colorIndex: 0),
                PatchCable(fromModuleId: "dly", fromPortId: "out", toModuleId: "out", toPortId: "inR", colorIndex: 0)
            ]
        )
    }()

    static let berlinSupersaw: RackPatch = {
        let clk = ModuleInstance(id: "clk", type: .clock, row: 0, slotIndex: 0, params: ["bpm": 0.38, "swing": 0.0, "div": 0.5])
        let seq = ModuleInstance(id: "seq", type: .seqStep, row: 0, slotIndex: 1, params: [
            "s1": 0.42, "s2": 0.55, "s3": 0.68, "s4": 0.55,
            "s5": 0.78, "s6": 0.68, "s7": 0.55, "s8": 0.42, "gate": 0.65
        ])
        let saw = ModuleInstance(id: "saw", type: .supersaw, row: 0, slotIndex: 2, params: ["freq": 0.38, "detune": 0.42, "mix": 0.70, "sub": 0.35])
        let lfo = ModuleInstance(id: "lfo", type: .lfo, row: 0, slotIndex: 3, params: ["rate": 0.18, "wave": 0.0, "depth": 0.65])
        let vcf = ModuleInstance(id: "vcf", type: .vcf, row: 1, slotIndex: 0, params: ["cutoff": 0.48, "res": 0.28, "cvAmt": 0.42, "mode": 0.0])
        let rvb = ModuleInstance(id: "rvb", type: .fxReverb, row: 1, slotIndex: 1, params: ["size": 0.78, "damp": 0.35, "mix": 0.45])
        let scp = ModuleInstance(id: "scp", type: .scope, row: 1, slotIndex: 2, params: ["scale": 0.55])
        let out = ModuleInstance(id: "out", type: .out, row: 1, slotIndex: 3, params: ["volume": 0.68, "drive": 0.10])

        return RackPatch(
            id: "factory-berlin-saw",
            name: "Berlin Supersaw",
            description: "Lush detuned 7-saw arpeggio modulated by a slow LFO through hall reverb.",
            rowCount: 2,
            modules: [clk, seq, saw, lfo, vcf, rvb, scp, out],
            cables: [
                PatchCable(fromModuleId: "clk", fromPortId: "clk", toModuleId: "seq", toPortId: "clk", colorIndex: 1),
                PatchCable(fromModuleId: "seq", fromPortId: "cv", toModuleId: "saw", toPortId: "pitch", colorIndex: 4),
                PatchCable(fromModuleId: "saw", fromPortId: "out", toModuleId: "vcf", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "lfo", fromPortId: "out", toModuleId: "vcf", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vcf", fromPortId: "out", toModuleId: "rvb", toPortId: "in", colorIndex: 2),
                PatchCable(fromModuleId: "rvb", fromPortId: "out", toModuleId: "scp", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "scp", fromPortId: "out", toModuleId: "out", toPortId: "inL", colorIndex: 0),
                PatchCable(fromModuleId: "scp", fromPortId: "out", toModuleId: "out", toPortId: "inR", colorIndex: 0)
            ]
        )
    }()

    static let ambientPluck: RackPatch = {
        let clk = ModuleInstance(id: "clk", type: .clock, row: 0, slotIndex: 0, params: ["bpm": 0.32, "swing": 0.0, "div": 0.5])
        let euc = ModuleInstance(id: "euc", type: .euclid, row: 0, slotIndex: 1, params: ["steps": 1.0, "fills": 0.38, "rotate": 0.0])
        let seq = ModuleInstance(id: "seq", type: .seqStep, row: 0, slotIndex: 2, params: [
            "s1": 0.50, "s2": 0.62, "s3": 0.72, "s4": 0.85,
            "s5": 0.62, "s6": 0.50, "s7": 0.72, "s8": 0.90, "gate": 0.40
        ])
        let plk = ModuleInstance(id: "plk", type: .pluck, row: 1, slotIndex: 0, params: ["freq": 0.50, "decay": 0.80, "damp": 0.25])
        let dly = ModuleInstance(id: "dly", type: .fxDelay, row: 1, slotIndex: 1, params: ["time": 0.48, "fb": 0.58, "mix": 0.42])
        let rvb = ModuleInstance(id: "rvb", type: .fxReverb, row: 1, slotIndex: 2, params: ["size": 0.88, "damp": 0.30, "mix": 0.55])
        let out = ModuleInstance(id: "out", type: .out, row: 1, slotIndex: 3, params: ["volume": 0.78, "drive": 0.08])

        return RackPatch(
            id: "factory-ambient-pluck",
            name: "Ambient Pluck",
            description: "Euclidean-triggered Karplus-Strong plucked strings into delay and lush reverb.",
            rowCount: 2,
            modules: [clk, euc, seq, plk, dly, rvb, out],
            cables: [
                PatchCable(fromModuleId: "clk", fromPortId: "clk", toModuleId: "euc", toPortId: "clk", colorIndex: 1),
                PatchCable(fromModuleId: "clk", fromPortId: "div2", toModuleId: "seq", toPortId: "clk", colorIndex: 1),
                PatchCable(fromModuleId: "seq", fromPortId: "cv", toModuleId: "plk", toPortId: "pitch", colorIndex: 4),
                PatchCable(fromModuleId: "euc", fromPortId: "gate", toModuleId: "plk", toPortId: "trig", colorIndex: 5),
                PatchCable(fromModuleId: "plk", fromPortId: "out", toModuleId: "dly", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "dly", fromPortId: "out", toModuleId: "rvb", toPortId: "in", colorIndex: 2),
                PatchCable(fromModuleId: "rvb", fromPortId: "out", toModuleId: "out", toPortId: "inL", colorIndex: 0),
                PatchCable(fromModuleId: "rvb", fromPortId: "out", toModuleId: "out", toPortId: "inR", colorIndex: 0)
            ]
        )
    }()

    static let fmElectroBass: RackPatch = {
        let clk = ModuleInstance(id: "clk", type: .clock, row: 0, slotIndex: 0, params: ["bpm": 0.52, "swing": 0.12, "div": 0.5])
        let seq = ModuleInstance(id: "seq", type: .seqStep, row: 0, slotIndex: 1, params: [
            "s1": 0.25, "s2": 0.25, "s3": 0.38, "s4": 0.25,
            "s5": 0.50, "s6": 0.25, "s7": 0.42, "s8": 0.30, "gate": 0.48
        ])
        let fm = ModuleInstance(id: "fm", type: .fmOp, row: 0, slotIndex: 2, params: ["freq": 0.30, "ratio": 0.50, "index": 0.58, "fb": 0.25])
        let env = ModuleInstance(id: "env", type: .env, row: 0, slotIndex: 3, params: ["a": 0.01, "d": 0.22, "s": 0.18, "r": 0.15])
        let vca = ModuleInstance(id: "vca", type: .vca, row: 1, slotIndex: 0, params: ["gain": 0.85, "bias": 0.0])
        let dst = ModuleInstance(id: "dst", type: .fxDist, row: 1, slotIndex: 1, params: ["drive": 0.45, "tone": 0.62, "mix": 0.55])
        let out = ModuleInstance(id: "out", type: .out, row: 1, slotIndex: 2, params: ["volume": 0.70, "drive": 0.15])

        return RackPatch(
            id: "factory-fm-electro",
            name: "FM Electro Bass",
            description: "Punchy 2-operator FM bass with warm overdrive.",
            rowCount: 2,
            modules: [clk, seq, fm, env, vca, dst, out],
            cables: [
                PatchCable(fromModuleId: "clk", fromPortId: "clk", toModuleId: "seq", toPortId: "clk", colorIndex: 1),
                PatchCable(fromModuleId: "seq", fromPortId: "cv", toModuleId: "fm", toPortId: "pitch", colorIndex: 4),
                PatchCable(fromModuleId: "seq", fromPortId: "gate", toModuleId: "env", toPortId: "gate", colorIndex: 5),
                PatchCable(fromModuleId: "fm", fromPortId: "out", toModuleId: "vca", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "env", fromPortId: "out", toModuleId: "vca", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vca", fromPortId: "out", toModuleId: "dst", toPortId: "in", colorIndex: 2),
                PatchCable(fromModuleId: "dst", fromPortId: "out", toModuleId: "out", toPortId: "inL", colorIndex: 0),
                PatchCable(fromModuleId: "dst", fromPortId: "out", toModuleId: "out", toPortId: "inR", colorIndex: 0)
            ]
        )
    }()

    static let midiPolyVoice: RackPatch = {
        let midi = ModuleInstance(id: "midi", type: .midi, row: 0, slotIndex: 0, params: ["glide": 0.04, "octave": 0.50])
        let vco = ModuleInstance(id: "vco", type: .supersaw, row: 0, slotIndex: 1, params: ["freq": 0.45, "detune": 0.28, "mix": 0.60, "sub": 0.20])
        let env = ModuleInstance(id: "env", type: .env, row: 0, slotIndex: 2, params: ["a": 0.02, "d": 0.30, "s": 0.55, "r": 0.35])
        let vcf = ModuleInstance(id: "vcf", type: .vcf, row: 1, slotIndex: 0, params: ["cutoff": 0.52, "res": 0.25, "cvAmt": 0.50, "mode": 0.0])
        let vca = ModuleInstance(id: "vca", type: .vca, row: 1, slotIndex: 1, params: ["gain": 0.85, "bias": 0.0])
        let rvb = ModuleInstance(id: "rvb", type: .fxReverb, row: 1, slotIndex: 2, params: ["size": 0.65, "damp": 0.40, "mix": 0.30])
        let out = ModuleInstance(id: "out", type: .out, row: 1, slotIndex: 3, params: ["volume": 0.72, "drive": 0.12])

        return RackPatch(
            id: "factory-midi-voice",
            name: "CoreMIDI Lead",
            description: "Playable MIDI monosynth controlled by hardware MIDI or the on-screen keyboard.",
            rowCount: 2,
            modules: [midi, vco, env, vcf, vca, rvb, out],
            cables: [
                PatchCable(fromModuleId: "midi", fromPortId: "cv", toModuleId: "vco", toPortId: "pitch", colorIndex: 4),
                PatchCable(fromModuleId: "midi", fromPortId: "gate", toModuleId: "env", toPortId: "gate", colorIndex: 5),
                PatchCable(fromModuleId: "vco", fromPortId: "out", toModuleId: "vcf", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "env", fromPortId: "out", toModuleId: "vcf", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vcf", fromPortId: "out", toModuleId: "vca", toPortId: "in", colorIndex: 0),
                PatchCable(fromModuleId: "env", fromPortId: "out", toModuleId: "vca", toPortId: "cv", colorIndex: 3),
                PatchCable(fromModuleId: "vca", fromPortId: "out", toModuleId: "rvb", toPortId: "in", colorIndex: 2),
                PatchCable(fromModuleId: "rvb", fromPortId: "out", toModuleId: "out", toPortId: "inL", colorIndex: 0),
                PatchCable(fromModuleId: "rvb", fromPortId: "out", toModuleId: "out", toPortId: "inR", colorIndex: 0)
            ]
        )
    }()
}

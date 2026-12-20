import Foundation
import SwiftUI

enum ModuleCategory: String, CaseIterable, Codable, Identifiable {
    case io = "I/O"
    case sources = "Sources"
    case synths = "Synths"
    case clocks = "Clocks"
    case sequencers = "Seq"
    case utilities = "Utilities"
    case effects = "Effects"
    case mixers = "Mixers"
    case meters = "Meters"

    var id: String { rawValue }

    var accent: Color {
        switch self {
        case .io: return CowRackColors.sky
        case .sources: return CowRackColors.turquoise
        case .synths: return CowRackColors.violet
        case .clocks: return CowRackColors.amber
        case .sequencers: return CowRackColors.emerald
        case .utilities: return CowRackColors.textSecondary
        case .effects: return CowRackColors.rose
        case .mixers: return CowRackColors.amber
        case .meters: return CowRackColors.turquoise
        }
    }
}

enum PortDirection: String, Codable {
    case input
    case output
}

enum SignalKind: String, Codable {
    case audio
    case cv
    case pitch
    case gate

    var color: Color {
        switch self {
        case .audio: return CowRackColors.turquoise
        case .cv: return CowRackColors.violet
        case .pitch: return CowRackColors.sky
        case .gate: return CowRackColors.emerald
        }
    }
}

struct PortDef: Identifiable, Hashable {
    let id: String
    let label: String
    let direction: PortDirection
    let kind: SignalKind
}

struct ParamDef: Identifiable, Hashable {
    let id: String
    let label: String
    let defaultValue: Float // Normalized 0...1
    let format: String

    init(_ id: String, _ label: String, _ defaultValue: Float, format: String = "%.0f%%") {
        self.id = id
        self.label = label
        self.defaultValue = defaultValue
        self.format = format
    }
}

enum ModuleType: String, CaseIterable, Codable, Identifiable {
    case clock = "CLOCK"
    case seqStep = "SEQ:STEP"
    case euclid = "EUCLID"
    case vco = "VCO"
    case supersaw = "SUPERSAW"
    case fmOp = "FM:OP"
    case pluck = "PLUCK"
    case noise = "NOISE"
    case lfo = "LFO"
    case env = "ENV"
    case vcf = "VCF"
    case vca = "VCA"
    case fxDelay = "FX:DLY1"
    case fxReverb = "FX:RVB1"
    case fxDist = "FX:DIST"
    case mix4 = "MIX:4"
    case midi = "MIDI"
    case scope = "SCOPE"
    case out = "OUT"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .clock: return "CLOCK"
        case .seqStep: return "SEQ:STEP"
        case .euclid: return "EUCLID"
        case .vco: return "VCO"
        case .supersaw: return "SUPERSAW"
        case .fmOp: return "FM:OP"
        case .pluck: return "PLUCK"
        case .noise: return "NOISE"
        case .lfo: return "LFO"
        case .env: return "ENV"
        case .vcf: return "VCF"
        case .vca: return "VCA"
        case .fxDelay: return "FX:DLY"
        case .fxReverb: return "FX:RVB"
        case .fxDist: return "FX:DIST"
        case .mix4: return "MIX:4"
        case .midi: return "MIDI"
        case .scope: return "SCOPE"
        case .out: return "OUT"
        }
    }

    var subtitle: String {
        switch self {
        case .clock: return "Master BPM"
        case .seqStep: return "8-Step CV"
        case .euclid: return "Euclid Gate"
        case .vco: return "Analog Osc"
        case .supersaw: return "7-Saw Synth"
        case .fmOp: return "2-Op FM"
        case .pluck: return "Karplus"
        case .noise: return "White/Pink"
        case .lfo: return "Modulator"
        case .env: return "ADSR Env"
        case .vcf: return "Ladder VCF"
        case .vca: return "Amp / Gain"
        case .fxDelay: return "Stereo Dly"
        case .fxReverb: return "Lush Verb"
        case .fxDist: return "Soft Drive"
        case .mix4: return "4-Ch Mixer"
        case .midi: return "CoreMIDI In"
        case .scope: return "OLED Scope"
        case .out: return "Stereo Out"
        }
    }

    var category: ModuleCategory {
        switch self {
        case .out, .midi: return .io
        case .vco, .noise, .pluck: return .sources
        case .supersaw, .fmOp: return .synths
        case .clock, .euclid: return .clocks
        case .seqStep: return .sequencers
        case .lfo, .env, .vcf, .vca: return .utilities
        case .fxDelay, .fxReverb, .fxDist: return .effects
        case .mix4: return .mixers
        case .scope: return .meters
        }
    }

    var hpWidth: Int {
        switch self {
        case .seqStep: return 24
        case .scope, .mix4: return 20
        case .supersaw, .env, .fxDelay, .fxReverb: return 16
        default: return 14
        }
    }

    var params: [ParamDef] {
        switch self {
        case .clock:
            return [
                ParamDef("bpm", "BPM", 0.45),
                ParamDef("swing", "SWING", 0.0),
                ParamDef("div", "DIV", 0.5)
            ]
        case .seqStep:
            return [
                ParamDef("s1", "S1", 0.50),
                ParamDef("s2", "S2", 0.62),
                ParamDef("s3", "S3", 0.50),
                ParamDef("s4", "S4", 0.75),
                ParamDef("s5", "S5", 0.50),
                ParamDef("s6", "S6", 0.87),
                ParamDef("s7", "S7", 0.75),
                ParamDef("s8", "S8", 0.62),
                ParamDef("gate", "GATE", 0.55)
            ]
        case .euclid:
            return [
                ParamDef("steps", "STEPS", 1.0),
                ParamDef("fills", "FILLS", 0.35),
                ParamDef("rotate", "ROT", 0.0)
            ]
        case .vco:
            return [
                ParamDef("freq", "FREQ", 0.40),
                ParamDef("wave", "WAVE", 0.35),
                ParamDef("pw", "PW", 0.50),
                ParamDef("fmAmt", "FM", 0.0)
            ]
        case .supersaw:
            return [
                ParamDef("freq", "FREQ", 0.38),
                ParamDef("detune", "DETUNE", 0.35),
                ParamDef("mix", "SPREAD", 0.65),
                ParamDef("sub", "SUB", 0.25)
            ]
        case .fmOp:
            return [
                ParamDef("freq", "FREQ", 0.40),
                ParamDef("ratio", "RATIO", 0.50),
                ParamDef("index", "INDEX", 0.35),
                ParamDef("fb", "FB", 0.15)
            ]
        case .pluck:
            return [
                ParamDef("freq", "PITCH", 0.45),
                ParamDef("decay", "DECAY", 0.65),
                ParamDef("damp", "DAMP", 0.35)
            ]
        case .noise:
            return [
                ParamDef("color", "COLOR", 0.50),
                ParamDef("level", "LEVEL", 0.70)
            ]
        case .lfo:
            return [
                ParamDef("rate", "RATE", 0.25),
                ParamDef("wave", "WAVE", 0.0),
                ParamDef("depth", "DEPTH", 0.80)
            ]
        case .env:
            return [
                ParamDef("a", "ATK", 0.04),
                ParamDef("d", "DEC", 0.28),
                ParamDef("s", "SUS", 0.35),
                ParamDef("r", "REL", 0.30)
            ]
        case .vcf:
            return [
                ParamDef("cutoff", "CUTOFF", 0.55),
                ParamDef("res", "RES", 0.35),
                ParamDef("cvAmt", "CV AMT", 0.50),
                ParamDef("mode", "MODE", 0.0)
            ]
        case .vca:
            return [
                ParamDef("gain", "GAIN", 0.80),
                ParamDef("bias", "BIAS", 0.0)
            ]
        case .fxDelay:
            return [
                ParamDef("time", "TIME", 0.38),
                ParamDef("fb", "FDBK", 0.45),
                ParamDef("mix", "MIX", 0.35)
            ]
        case .fxReverb:
            return [
                ParamDef("size", "SIZE", 0.65),
                ParamDef("damp", "DAMP", 0.40),
                ParamDef("mix", "MIX", 0.30)
            ]
        case .fxDist:
            return [
                ParamDef("drive", "DRIVE", 0.35),
                ParamDef("tone", "TONE", 0.65),
                ParamDef("mix", "MIX", 0.55)
            ]
        case .mix4:
            return [
                ParamDef("ch1", "CH1", 0.75),
                ParamDef("ch2", "CH2", 0.75),
                ParamDef("ch3", "CH3", 0.50),
                ParamDef("ch4", "CH4", 0.50)
            ]
        case .midi:
            return [
                ParamDef("glide", "GLIDE", 0.05),
                ParamDef("octave", "OCT", 0.50)
            ]
        case .scope:
            return [
                ParamDef("scale", "SCALE", 0.50)
            ]
        case .out:
            return [
                ParamDef("volume", "MASTER", 0.72),
                ParamDef("drive", "CLIP", 0.15)
            ]
        }
    }

    var ports: [PortDef] {
        switch self {
        case .clock:
            return [
                PortDef(id: "clk", label: "CLK", direction: .output, kind: .gate),
                PortDef(id: "div2", label: "/2", direction: .output, kind: .gate)
            ]
        case .seqStep:
            return [
                PortDef(id: "clk", label: "CLK", direction: .input, kind: .gate),
                PortDef(id: "cv", label: "1V/O", direction: .output, kind: .pitch),
                PortDef(id: "gate", label: "GATE", direction: .output, kind: .gate)
            ]
        case .euclid:
            return [
                PortDef(id: "clk", label: "CLK", direction: .input, kind: .gate),
                PortDef(id: "gate", label: "GATE", direction: .output, kind: .gate)
            ]
        case .vco, .supersaw, .fmOp:
            return [
                PortDef(id: "pitch", label: "1V/O", direction: .input, kind: .pitch),
                PortDef(id: "fm", label: "FM", direction: .input, kind: .cv),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .pluck:
            return [
                PortDef(id: "pitch", label: "1V/O", direction: .input, kind: .pitch),
                PortDef(id: "trig", label: "TRIG", direction: .input, kind: .gate),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .noise:
            return [
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .lfo:
            return [
                PortDef(id: "out", label: "CV", direction: .output, kind: .cv)
            ]
        case .env:
            return [
                PortDef(id: "gate", label: "GATE", direction: .input, kind: .gate),
                PortDef(id: "out", label: "ENV", direction: .output, kind: .cv)
            ]
        case .vcf:
            return [
                PortDef(id: "in", label: "IN", direction: .input, kind: .audio),
                PortDef(id: "cv", label: "CV", direction: .input, kind: .cv),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .vca:
            return [
                PortDef(id: "in", label: "IN", direction: .input, kind: .audio),
                PortDef(id: "cv", label: "CV", direction: .input, kind: .cv),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .fxDelay, .fxReverb, .fxDist:
            return [
                PortDef(id: "in", label: "IN", direction: .input, kind: .audio),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .mix4:
            return [
                PortDef(id: "in1", label: "IN1", direction: .input, kind: .audio),
                PortDef(id: "in2", label: "IN2", direction: .input, kind: .audio),
                PortDef(id: "in3", label: "IN3", direction: .input, kind: .audio),
                PortDef(id: "in4", label: "IN4", direction: .input, kind: .audio),
                PortDef(id: "out", label: "OUT", direction: .output, kind: .audio)
            ]
        case .midi:
            return [
                PortDef(id: "cv", label: "1V/O", direction: .output, kind: .pitch),
                PortDef(id: "gate", label: "GATE", direction: .output, kind: .gate),
                PortDef(id: "vel", label: "VEL", direction: .output, kind: .cv)
            ]
        case .scope:
            return [
                PortDef(id: "in", label: "IN", direction: .input, kind: .audio),
                PortDef(id: "out", label: "THRU", direction: .output, kind: .audio)
            ]
        case .out:
            return [
                PortDef(id: "inL", label: "IN L", direction: .input, kind: .audio),
                PortDef(id: "inR", label: "IN R", direction: .input, kind: .audio)
            ]
        }
    }

    func defaultParams() -> [String: Float] {
        var dict: [String: Float] = [:]
        for p in params {
            dict[p.id] = p.defaultValue
        }
        return dict
    }
}

struct ModuleInstance: Identifiable, Codable, Equatable {
    var id: String
    var type: ModuleType
    var row: Int
    var slotIndex: Int
    var params: [String: Float]

    init(id: String = UUID().uuidString, type: ModuleType, row: Int = 0, slotIndex: Int = 0, params: [String: Float]? = nil) {
        self.id = id
        self.type = type
        self.row = row
        self.slotIndex = slotIndex
        self.params = params ?? type.defaultParams()
    }
}

struct PatchCable: Identifiable, Codable, Equatable {
    var id: String
    var fromModuleId: String
    var fromPortId: String
    var toModuleId: String
    var toPortId: String
    var colorIndex: Int

    init(id: String = UUID().uuidString, fromModuleId: String, fromPortId: String, toModuleId: String, toPortId: String, colorIndex: Int = 0) {
        self.id = id
        self.fromModuleId = fromModuleId
        self.fromPortId = fromPortId
        self.toModuleId = toModuleId
        self.toPortId = toPortId
        self.colorIndex = colorIndex
    }
}

struct RackPatch: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var description: String
    var rowCount: Int
    var modules: [ModuleInstance]
    var cables: [PatchCable]

    init(id: String = UUID().uuidString, name: String, description: String = "", rowCount: Int = 2, modules: [ModuleInstance], cables: [PatchCable]) {
        self.id = id
        self.name = name
        self.description = description
        self.rowCount = rowCount
        self.modules = modules
        self.cables = cables
    }
}

struct PortRef: Hashable {
    let moduleId: String
    let portId: String
    let direction: PortDirection
    let kind: SignalKind
}

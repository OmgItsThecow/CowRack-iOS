import Foundation
import AVFoundation

/// Real-time Eurorack modular DSP engine powered by AVAudioEngine + AVAudioSourceNode.
final class ModularAudioEngine {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let sampleRate: Double = 44100.0
    private var isRunning = false

    private let lock = NSLock()
    private var modules: [String: RuntimeModule] = [:]
    private var orderedIds: [String] = []
    private var outModuleId: String?
    private var activePatchCables: [PatchCable] = []

    // MIDI / Keyboard state
    private var midiNote: Float = 60.0
    private var midiGate: Float = 0.0
    private var midiVelocity: Float = 0.8

    // Scope waveform snapshot
    private var scopeBuffer: [Float] = Array(repeating: 0, count: 128)
    private var scopeWriteIdx = 0
    private var scopeDecimCounter = 0
    private var hasScopeModule = false

    init() {
        configureAudioSession()
        observeAudioNotifications()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func observeAudioNotifications() {
        #if os(iOS)
        let nc = NotificationCenter.default
        nc.addObserver(
            self,
            selector: #selector(handleInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        nc.addObserver(
            self,
            selector: #selector(handleConfigurationChange(_:)),
            name: .AVAudioEngineConfigurationChange,
            object: engine
        )
        #endif
    }

    #if os(iOS)
    @objc private func handleInterruption(_ notification: Notification) {
        guard let info = notification.userInfo,
              let typeRaw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else { return }

        if type == .ended, isRunning {
            do {
                try AVAudioSession.sharedInstance().setActive(true)
                try engine.start()
            } catch {
                print("CowRack failed to restart after interruption: \(error)")
            }
        }
    }

    @objc private func handleConfigurationChange(_ notification: Notification) {
        guard isRunning else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isRunning else { return }
            do {
                try self.engine.start()
            } catch {
                print("CowRack failed to restart after config change: \(error)")
            }
        }
    }
    #endif

    private func configureAudioSession() {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setPreferredIOBufferDuration(0.0058) // ~256 frames at 44.1kHz
            try session.setActive(true)
        } catch {
            print("CowRack AVAudioSession error: \(error)")
        }
        #endif
    }

    func loadPatch(_ patch: RackPatch) {
        lock.lock()
        defer { lock.unlock() }

        var newModules: [String: RuntimeModule] = [:]
        var outId: String?
        var foundScope = false
        for m in patch.modules {
            let rt = RuntimeModule(instance: m, sampleRate: Float(sampleRate))
            newModules[m.id] = rt
            if m.type == .out {
                outId = m.id
            } else if m.type == .scope {
                foundScope = true
            }
        }
        modules = newModules
        orderedIds = patch.modules.map { $0.id }
        activePatchCables = patch.cables
        outModuleId = outId
        hasScopeModule = foundScope
    }

    func updateParam(moduleId: String, paramId: String, value: Float) {
        lock.lock()
        modules[moduleId]?.params[paramId] = value
        lock.unlock()
    }

    func noteOn(note: UInt8, velocity: UInt8) {
        lock.lock()
        midiNote = Float(note)
        midiVelocity = Float(velocity) / 127.0
        midiGate = 1.0
        lock.unlock()
    }

    func noteOff(note: UInt8) {
        lock.lock()
        if Int(midiNote) == Int(note) {
            midiGate = 0.0
        }
        lock.unlock()
    }

    func getScopeSnapshot() -> [Float] {
        lock.lock()
        let copy = scopeBuffer
        lock.unlock()
        return copy
    }

    func start() {
        guard !isRunning else { return }
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!

        let node = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let left = abl[0].mData!.assumingMemoryBound(to: Float.self)
            let right = abl.count > 1 ? abl[1].mData!.assumingMemoryBound(to: Float.self) : left

            self.lock.lock()
            let count = Int(frameCount)
            for frame in 0..<count {
                let (l, r) = self.processOneSample()
                left[frame] = l
                right[frame] = r
            }
            self.lock.unlock()
            return noErr
        }

        sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
            isRunning = true
        } catch {
            print("CowRack AVAudioEngine start failed: \(error)")
        }
    }

    func stop() {
        guard isRunning else { return }
        engine.stop()
        if let node = sourceNode {
            engine.detach(node)
            sourceNode = nil
        }
        isRunning = false
    }

    private func processOneSample() -> (Float, Float) {
        // 1. Route previous outputs into inputs
        for id in orderedIds {
            modules[id]?.clearInputs()
        }
        for cable in activePatchCables {
            guard let src = modules[cable.fromModuleId],
                  let dst = modules[cable.toModuleId] else { continue }
            let val = src.outputs[cable.fromPortId] ?? 0
            dst.inputs[cable.toPortId, default: 0] += val
        }

        // 2. Tick each module
        var scopeSample: Float? = nil
        for id in orderedIds {
            guard let mod = modules[id] else { continue }
            mod.process(sr: Float(sampleRate), midiNote: midiNote, midiGate: midiGate, midiVel: midiVelocity)
            if mod.type == .scope {
                scopeSample = mod.outputs["out"] ?? 0
            }
        }

        // 3. Read OUT module
        guard let outId = outModuleId, let outMod = modules[outId] else {
            return (0, 0)
        }
        let vol = outMod.params["volume"] ?? 0.72
        let drive = 1.0 + (outMod.params["drive"] ?? 0.1) * 2.5
        let inL = outMod.inputs["inL"] ?? 0
        let inR = outMod.inputs["inR"] ?? inL

        let l = tanhf(inL * drive) * vol * 0.65
        let r = tanhf(inR * drive) * vol * 0.65

        scopeDecimCounter += 1
        if scopeDecimCounter >= 4 {
            scopeDecimCounter = 0
            scopeBuffer[scopeWriteIdx] = hasScopeModule ? (scopeSample ?? 0) : ((l + r) * 0.5)
            scopeWriteIdx = (scopeWriteIdx + 1) % scopeBuffer.count
        }

        return (l, r)
    }
}

private final class RuntimeModule {
    let type: ModuleType
    var params: [String: Float]
    var inputs: [String: Float] = [:]
    var outputs: [String: Float] = [:]

    // Internal DSP state
    private var phase: Float = 0
    private var phase2: Float = 0
    private var sawPhases: [Float] = [0, 0.13, 0.27, 0.41, 0.57, 0.71, 0.89]
    private var lastClk: Float = 0
    private var lastGate: Float = 0
    private var stepIndex: Int = 0
    private var divCounter: Int = 0
    private var envStage: Int = 0 // 0=idle, 1=atk, 2=dec, 3=sus, 4=rel
    private var envVal: Float = 0
    private var lp1: Float = 0
    private var lp2: Float = 0
    private var delayBuf: [Float] = Array(repeating: 0, count: 44100)
    private var delayIdx: Int = 0
    private var revBuf1: [Float] = Array(repeating: 0, count: 4801)
    private var revBuf2: [Float] = Array(repeating: 0, count: 6427)
    private var revBuf3: [Float] = Array(repeating: 0, count: 8191)
    private var revIdx1 = 0
    private var revIdx2 = 0
    private var revIdx3 = 0
    private var pluckBuf: [Float] = Array(repeating: 0, count: 1024)
    private var pluckIdx = 0
    private var pluckLen = 200
    private var noiseState: UInt32 = 0x12345678
    private var pinkState: Float = 0

    init(instance: ModuleInstance, sampleRate: Float) {
        self.type = instance.type
        self.params = instance.params
    }

    func clearInputs() {
        inputs.removeAll(keepingCapacity: true)
    }

    private func nextWhiteNoise() -> Float {
        noiseState = noiseState &* 1664525 &+ 1013904223
        return Float(Int32(bitPattern: noiseState)) / Float(Int32.max)
    }

    private func pitchCvToHz(baseParam: Float, cv: Float) -> Float {
        // Base range ~32 Hz to 1046 Hz + 1V/Oct CV
        let baseNote = 24.0 + baseParam * 60.0 + cv * 12.0
        return 440.0 * powf(2.0, (baseNote - 69.0) / 12.0)
    }

    func process(sr: Float, midiNote: Float, midiGate: Float, midiVel: Float) {
        switch type {
        case .clock:
            let bpm = 40.0 + (params["bpm"] ?? 0.45) * 180.0
            let hz = (bpm / 60.0) * 4.0 // 16th notes
            phase += hz / sr
            if phase >= 1.0 {
                phase -= 1.0
                divCounter = (divCounter + 1) % 2
            }
            let gateWidth = 0.25 + (params["swing"] ?? 0) * 0.1
            let clkOut: Float = phase < gateWidth ? 1.0 : 0.0
            outputs["clk"] = clkOut
            outputs["div2"] = (divCounter == 0 && phase < gateWidth) ? 1.0 : 0.0

        case .seqStep:
            let clk = inputs["clk"] ?? 0
            if clk > 0.5 && lastClk <= 0.5 {
                stepIndex = (stepIndex + 1) % 8
            }
            lastClk = clk
            let key = "s\(stepIndex + 1)"
            let val = params[key] ?? 0.5
            outputs["cv"] = (val - 0.5) * 4.0 // +/- 2 octaves
            outputs["gate"] = clk > 0.5 ? 1.0 : 0.0

        case .euclid:
            let clk = inputs["clk"] ?? 0
            if clk > 0.5 && lastClk <= 0.5 {
                stepIndex = (stepIndex + 1) % 16
            }
            lastClk = clk
            let fills = max(1, Int((params["fills"] ?? 0.35) * 16.0))
            let rot = Int((params["rotate"] ?? 0.0) * 15.0)
            let pos = (stepIndex + rot) % 16
            let hit = ((pos * fills) % 16) < fills
            outputs["gate"] = (hit && clk > 0.5) ? 1.0 : 0.0

        case .vco:
            let cv = inputs["pitch"] ?? 0
            let fm = (inputs["fm"] ?? 0) * (params["fmAmt"] ?? 0) * 120.0
            let freq = max(20, pitchCvToHz(baseParam: params["freq"] ?? 0.4, cv: cv) + fm)
            phase += freq / sr
            if phase >= 1.0 { phase -= 1.0 }
            let wave = params["wave"] ?? 0.35
            let saw = phase * 2.0 - 1.0
            let sq = phase < (params["pw"] ?? 0.5) ? Float(1.0) : Float(-1.0)
            let tri = 1.0 - 4.0 * abs(phase - 0.5)
            let sample: Float
            if wave < 0.33 {
                sample = tri * (1.0 - wave * 3.0) + saw * (wave * 3.0)
            } else if wave < 0.66 {
                let t = (wave - 0.33) * 3.0
                sample = saw * (1.0 - t) + sq * t
            } else {
                sample = sq
            }
            outputs["out"] = sample * 0.5

        case .supersaw:
            let cv = inputs["pitch"] ?? 0
            let baseFreq = max(20, pitchCvToHz(baseParam: params["freq"] ?? 0.38, cv: cv))
            let detune = (params["detune"] ?? 0.35) * 0.045
            let offsets: [Float] = [-3, -2, -1, 0, 1, 2, 3]
            var sum: Float = 0
            for i in 0..<7 {
                let f = baseFreq * (1.0 + offsets[i] * detune)
                sawPhases[i] += f / sr
                if sawPhases[i] >= 1.0 { sawPhases[i] -= 1.0 }
                sum += (sawPhases[i] * 2.0 - 1.0)
            }
            phase += (baseFreq * 0.5) / sr
            if phase >= 1.0 { phase -= 1.0 }
            let sub = (phase < 0.5 ? Float(1.0) : Float(-1.0)) * (params["sub"] ?? 0.25)
            outputs["out"] = (sum / 7.0 + sub * 0.4) * 0.55

        case .fmOp:
            let cv = inputs["pitch"] ?? 0
            let carrierHz = max(20, pitchCvToHz(baseParam: params["freq"] ?? 0.4, cv: cv))
            let ratio = 0.5 + (params["ratio"] ?? 0.5) * 7.5
            let modHz = carrierHz * ratio
            let index = (params["index"] ?? 0.35) * 6.0
            phase2 += modHz / sr
            if phase2 >= 1.0 { phase2 -= 1.0 }
            let mod = sinf(phase2 * 2.0 * .pi) * index
            phase += carrierHz / sr
            if phase >= 1.0 { phase -= 1.0 }
            outputs["out"] = sinf(phase * 2.0 * .pi + mod) * 0.55

        case .pluck:
            let cv = inputs["pitch"] ?? 0
            let trig = inputs["trig"] ?? 0
            let freq = max(55, pitchCvToHz(baseParam: params["freq"] ?? 0.45, cv: cv))
            pluckLen = min(pluckBuf.count - 1, max(8, Int(sr / freq)))
            if trig > 0.5 && lastGate <= 0.5 {
                for i in 0..<pluckLen {
                    pluckBuf[i] = nextWhiteNoise() * 0.9
                }
            }
            lastGate = trig
            let curr = pluckBuf[pluckIdx]
            let next = pluckBuf[(pluckIdx + 1) % pluckLen]
            let decay = 0.94 + (params["decay"] ?? 0.65) * 0.056
            let damp = params["damp"] ?? 0.35
            let filtered = (curr * (1.0 - damp) + next * damp) * decay
            pluckBuf[pluckIdx] = filtered
            pluckIdx = (pluckIdx + 1) % pluckLen
            outputs["out"] = curr * 0.7

        case .noise:
            let w = nextWhiteNoise()
            pinkState = pinkState * 0.96 + w * 0.08
            let color = params["color"] ?? 0.5
            let level = params["level"] ?? 0.7
            outputs["out"] = (pinkState * (1.0 - color) + w * color) * level * 0.5

        case .lfo:
            let rate = 0.08 + powf(params["rate"] ?? 0.25, 2.0) * 18.0
            phase += rate / sr
            if phase >= 1.0 { phase -= 1.0 }
            let depth = params["depth"] ?? 0.8
            outputs["out"] = sinf(phase * 2.0 * .pi) * depth

        case .env:
            let gate = inputs["gate"] ?? 0
            if gate > 0.5 && lastGate <= 0.5 {
                envStage = 1
            } else if gate <= 0.5 && lastGate > 0.5 {
                envStage = 4
            }
            lastGate = gate
            let atk = max(0.002, (params["a"] ?? 0.04) * 1.5)
            let dec = max(0.005, (params["d"] ?? 0.28) * 2.0)
            let sus = params["s"] ?? 0.35
            let rel = max(0.005, (params["r"] ?? 0.30) * 2.5)
            switch envStage {
            case 1:
                envVal += 1.0 / (atk * sr)
                if envVal >= 1.0 { envVal = 1.0; envStage = 2 }
            case 2:
                envVal -= (1.0 - sus) / (dec * sr)
                if envVal <= sus { envVal = sus; envStage = 3 }
            case 3:
                envVal = sus
            case 4:
                envVal -= max(0.0001, envVal) / (rel * sr)
                if envVal <= 0.001 { envVal = 0; envStage = 0 }
            default:
                envVal = 0
            }
            outputs["out"] = envVal

        case .vcf:
            let x = inputs["in"] ?? 0
            let cv = (inputs["cv"] ?? 0) * (params["cvAmt"] ?? 0.5)
            let cutoffNorm = min(0.98, max(0.02, (params["cutoff"] ?? 0.55) + cv * 0.55))
            let f = min(0.85, 2.0 * sinf(.pi * (40.0 + powf(cutoffNorm, 2.5) * 9000.0) / sr))
            let res = (params["res"] ?? 0.35) * 3.2
            let fb = res * (lp2 - lp1 * 0.15)
            lp1 += f * (tanhf(x - fb) - lp1)
            lp2 += f * (lp1 - lp2)
            outputs["out"] = lp2

        case .vca:
            let x = inputs["in"] ?? 0
            let cv = inputs["cv"] ?? 1.0
            let gain = params["gain"] ?? 0.8
            let bias = params["bias"] ?? 0.0
            outputs["out"] = x * max(0, cv + bias) * gain

        case .fxDelay:
            let x = inputs["in"] ?? 0
            let delaySamples = max(64, min(delayBuf.count - 1, Int((0.05 + (params["time"] ?? 0.38) * 0.8) * sr)))
            let readIdx = (delayIdx - delaySamples + delayBuf.count) % delayBuf.count
            let d = delayBuf[readIdx]
            let fb = params["fb"] ?? 0.45
            let mix = params["mix"] ?? 0.35
            delayBuf[delayIdx] = tanhf(x + d * fb)
            delayIdx = (delayIdx + 1) % delayBuf.count
            outputs["out"] = x * (1.0 - mix) + d * mix

        case .fxReverb:
            let x = inputs["in"] ?? 0
            let size = 0.55 + (params["size"] ?? 0.65) * 0.36
            let mix = params["mix"] ?? 0.30
            let o1 = revBuf1[revIdx1]
            let o2 = revBuf2[revIdx2]
            let o3 = revBuf3[revIdx3]
            revBuf1[revIdx1] = x + o1 * size
            revBuf2[revIdx2] = x + o2 * size * 0.96
            revBuf3[revIdx3] = x + o3 * size * 0.92
            revIdx1 = (revIdx1 + 1) % revBuf1.count
            revIdx2 = (revIdx2 + 1) % revBuf2.count
            revIdx3 = (revIdx3 + 1) % revBuf3.count
            let wet = (o1 + o2 + o3) * 0.33
            outputs["out"] = x * (1.0 - mix) + wet * mix

        case .fxDist:
            let x = inputs["in"] ?? 0
            let drive = 1.0 + (params["drive"] ?? 0.35) * 8.0
            let mix = params["mix"] ?? 0.55
            let wet = tanhf(x * drive)
            outputs["out"] = x * (1.0 - mix) + wet * mix

        case .mix4:
            let s = (inputs["in1"] ?? 0) * (params["ch1"] ?? 0.75)
                + (inputs["in2"] ?? 0) * (params["ch2"] ?? 0.75)
                + (inputs["in3"] ?? 0) * (params["ch3"] ?? 0.5)
                + (inputs["in4"] ?? 0) * (params["ch4"] ?? 0.5)
            outputs["out"] = s * 0.5

        case .midi:
            let oct = (params["octave"] ?? 0.5) - 0.5
            outputs["cv"] = (midiNote - 60.0) / 12.0 + roundf(oct * 4.0)
            outputs["gate"] = midiGate
            outputs["vel"] = midiVel

        case .scope:
            outputs["out"] = inputs["in"] ?? 0

        case .out:
            break
        }
    }
}

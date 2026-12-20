import Foundation
import Combine
import SwiftUI

final class RackViewModel: ObservableObject {
    @Published var currentPatch: RackPatch
    @Published var isPlaying: Bool = false
    @Published var showPatchLibrary: Bool = false
    @Published var showAddModule: Bool = false
    @Published var showKeyboard: Bool = false
    @Published var pendingPort: PortRef?
    @Published var scopeSamples: [Float] = Array(repeating: 0, count: 128)
    @Published var cableCounter: Int = 0

    let audioEngine = ModularAudioEngine()
    let midiManager = CoreMidiManager()
    private var scopeTimer: Timer?

    init() {
        let initial = FactoryPatches.acid303
        self.currentPatch = initial
        self.audioEngine.loadPatch(initial)

        midiManager.onNoteOn = { [weak self] note, vel in
            self?.audioEngine.noteOn(note: note, velocity: vel)
        }
        midiManager.onNoteOff = { [weak self] note in
            self?.audioEngine.noteOff(note: note)
        }
    }

    deinit {
        scopeTimer?.invalidate()
        audioEngine.stop()
    }

    func toggleAudio() {
        if isPlaying {
            audioEngine.stop()
            scopeTimer?.invalidate()
            scopeTimer = nil
            isPlaying = false
        } else {
            audioEngine.start()
            isPlaying = true
            scopeTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                self.scopeSamples = self.audioEngine.getScopeSnapshot()
            }
        }
    }

    func loadPatch(_ patch: RackPatch) {
        currentPatch = patch
        pendingPort = nil
        audioEngine.loadPatch(patch)
    }

    func updateParam(moduleId: String, paramId: String, value: Float) {
        let clamped = min(1.0, max(0.0, value))
        if let idx = currentPatch.modules.firstIndex(where: { $0.id == moduleId }) {
            currentPatch.modules[idx].params[paramId] = clamped
        }
        audioEngine.updateParam(moduleId: moduleId, paramId: paramId, value: clamped)
    }

    func addModule(_ type: ModuleType, row: Int = 0) {
        let slot = currentPatch.modules.filter { $0.row == row }.count
        let mod = ModuleInstance(type: type, row: row, slotIndex: slot)
        currentPatch.modules.append(mod)
        audioEngine.loadPatch(currentPatch)
    }

    func removeModule(id: String) {
        currentPatch.modules.removeAll { $0.id == id }
        currentPatch.cables.removeAll { $0.fromModuleId == id || $0.toModuleId == id }
        if pendingPort?.moduleId == id {
            pendingPort = nil
        }
        audioEngine.loadPatch(currentPatch)
    }

    func handlePortTap(moduleId: String, port: PortDef) {
        let tapped = PortRef(moduleId: moduleId, portId: port.id, direction: port.direction, kind: port.kind)

        // If tapping same port, cancel selection
        if pendingPort == tapped {
            pendingPort = nil
            return
        }

        // If nothing selected yet, select it
        guard let first = pendingPort else {
            pendingPort = tapped
            return
        }

        // Same direction? Switch selection to the newly tapped port
        if first.direction == tapped.direction {
            pendingPort = tapped
            return
        }

        let outRef = first.direction == .output ? first : tapped
        let inRef = first.direction == .input ? first : tapped

        // Toggle cable if it already exists
        if let existingIdx = currentPatch.cables.firstIndex(where: {
            $0.fromModuleId == outRef.moduleId &&
            $0.fromPortId == outRef.portId &&
            $0.toModuleId == inRef.moduleId &&
            $0.toPortId == inRef.portId
        }) {
            currentPatch.cables.remove(at: existingIdx)
        } else {
            let cable = PatchCable(
                fromModuleId: outRef.moduleId,
                fromPortId: outRef.portId,
                toModuleId: inRef.moduleId,
                toPortId: inRef.portId,
                colorIndex: cableCounter
            )
            cableCounter += 1
            currentPatch.cables.append(cable)
        }

        pendingPort = nil
        audioEngine.loadPatch(currentPatch)
    }

    func isPortConnected(moduleId: String, portId: String) -> Color? {
        if let cable = currentPatch.cables.first(where: {
            ($0.fromModuleId == moduleId && $0.fromPortId == portId) ||
            ($0.toModuleId == moduleId && $0.toPortId == portId)
        }) {
            return CowRackColors.cableColor(at: cable.colorIndex)
        }
        return nil
    }

    func noteOn(_ note: UInt8) {
        audioEngine.noteOn(note: note, velocity: 100)
    }

    func noteOff(_ note: UInt8) {
        audioEngine.noteOff(note: note)
    }
}

import Foundation
import CoreMIDI

final class CoreMidiManager: ObservableObject {
    @Published var connectedSources: [String] = []
    @Published var lastNoteDescription: String = "No MIDI"

    var onNoteOn: ((UInt8, UInt8) -> Void)?
    var onNoteOff: ((UInt8) -> Void)?

    private var midiClient: MIDIClientRef = 0
    private var inputPort: MIDIPortRef = 0

    init() {
        setup()
    }

    deinit {
        if inputPort != 0 { MIDIPortDispose(inputPort) }
        if midiClient != 0 { MIDIClientDispose(midiClient) }
    }

    private func setup() {
        let clientName = "CowRackMIDI" as CFString
        let status = MIDIClientCreateWithBlock(clientName, &midiClient) { [weak self] _ in
            DispatchQueue.main.async {
                self?.refreshSources()
            }
        }
        guard status == noErr else { return }

        let portName = "CowRackInput" as CFString
        let portStatus = MIDIInputPortCreateWithProtocol(
            midiClient,
            portName,
            ._1_0,
            &inputPort
        ) { [weak self] eventList, _ in
            self?.handleEventList(eventList)
        }
        guard portStatus == noErr else { return }

        refreshSources()
    }

    func refreshSources() {
        let count = MIDIGetNumberOfSources()
        var names: [String] = []
        for i in 0..<count {
            let source = MIDIGetSource(i)
            MIDIPortConnectSource(inputPort, source, nil)
            var name: Unmanaged<CFString>?
            if MIDIObjectGetStringProperty(source, kMIDIPropertyName, &name) == noErr,
               let cfName = name?.takeRetainedValue() {
                names.append(cfName as String)
            } else {
                names.append("MIDI Source \(i + 1)")
            }
        }
        connectedSources = names
    }

    private func handleEventList(_ eventListPtr: UnsafePointer<MIDIEventList>) {
        let list = eventListPtr.pointee
        var packet = list.packet
        for _ in 0..<list.numPackets {
            let word = packet.words.0
            let messageType = (word >> 28) & 0xF
            if messageType == 0x2 { // MIDI 1.0 Channel Voice
                let status = UInt8((word >> 16) & 0xF0)
                let data1 = UInt8((word >> 8) & 0x7F)
                let data2 = UInt8(word & 0x7F)

                if status == 0x90 && data2 > 0 {
                    onNoteOn?(data1, data2)
                    DispatchQueue.main.async {
                        self.lastNoteDescription = "Note \(data1) vel \(data2)"
                    }
                } else if status == 0x80 || (status == 0x90 && data2 == 0) {
                    onNoteOff?(data1)
                }
            }
            let nextPacket = withUnsafePointer(to: &packet) { ptr in
                MIDIEventPacketNext(ptr).pointee
            }
            packet = nextPacket
        }
    }
}

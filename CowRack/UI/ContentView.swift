import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: RackViewModel

    var body: some View {
        VStack(spacing: 0) {
            TopStudioBar()

            if let pending = vm.pendingPort {
                HStack(spacing: 8) {
                    Circle()
                        .fill(pending.kind.color)
                        .frame(width: 8, height: 8)
                    Text("Patching from \(pending.portId.uppercased()) (\(pending.direction == .output ? "OUT" : "IN")) — tap a matching jack to connect")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(CowRackColors.textPrimary)
                    Spacer()
                    Button("Cancel") { vm.pendingPort = nil }
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(CowRackColors.rose)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(CowRackColors.bgCard)
            }

            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 12) {
                    ForEach(0..<max(2, vm.currentPatch.rowCount), id: \.self) { rowIdx in
                        RackRowView(rowIndex: rowIdx)
                    }
                }
                .padding(12)
            }
            .background(CowRackColors.bgChassis)

            if vm.showKeyboard {
                MiniKeyboardView()
            }
        }
        .background(CowRackColors.bgChassis.ignoresSafeArea())
        .sheet(isPresented: $vm.showPatchLibrary) {
            PatchLibrarySheet()
                .environmentObject(vm)
        }
        .sheet(isPresented: $vm.showAddModule) {
            AddModuleSheet()
                .environmentObject(vm)
        }
    }
}

private struct TopStudioBar: View {
    @EnvironmentObject var vm: RackViewModel

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text("COWRACK")
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundColor(CowRackColors.turquoise)
                Text(vm.currentPatch.name)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(CowRackColors.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Button(action: { vm.showPatchLibrary = true }) {
                Label("Patches", systemImage: "folder.fill")
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(CowRackColors.bgCard)
                    .foregroundColor(CowRackColors.textPrimary)
                    .cornerRadius(8)
            }

            Button(action: { vm.showAddModule = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                    .padding(7)
                    .background(CowRackColors.bgCard)
                    .foregroundColor(CowRackColors.amber)
                    .cornerRadius(8)
            }

            Button(action: { vm.showKeyboard.toggle() }) {
                Image(systemName: "pianokeys")
                    .font(.system(size: 13, weight: .bold))
                    .padding(7)
                    .background(vm.showKeyboard ? CowRackColors.violet.opacity(0.25) : CowRackColors.bgCard)
                    .foregroundColor(vm.showKeyboard ? CowRackColors.violet : CowRackColors.textPrimary)
                    .cornerRadius(8)
            }

            Button(action: { vm.toggleAudio() }) {
                HStack(spacing: 4) {
                    Image(systemName: vm.isPlaying ? "stop.fill" : "play.fill")
                    Text(vm.isPlaying ? "STOP" : "RUN")
                }
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(vm.isPlaying ? CowRackColors.rose : CowRackColors.turquoise)
                .foregroundColor(Color(hex: 0x0A1416))
                .cornerRadius(8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(CowRackColors.bgRail)
        .overlay(
            Rectangle()
                .fill(CowRackColors.borderRail)
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

private struct RackRowView: View {
    @EnvironmentObject var vm: RackViewModel
    let rowIndex: Int

    var modules: [ModuleInstance] {
        vm.currentPatch.modules
            .filter { $0.row == rowIndex }
            .sorted { $0.slotIndex < $1.slotIndex }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top Eurorack rail
            HStack {
                Text("ROW \(rowIndex + 1)")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(CowRackColors.textMuted)
                Spacer()
                Text("\(modules.count) MODULES")
                    .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                    .foregroundColor(CowRackColors.textMuted)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(CowRackColors.bgRail)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 6) {
                    if modules.isEmpty {
                        Text("Empty rack row — tap + to add a module")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(CowRackColors.textMuted)
                            .frame(width: 260, height: 220)
                    } else {
                        ForEach(modules) { module in
                            ModuleFaceplateView(module: module)
                        }
                    }
                }
                .padding(8)
            }
            .background(CowRackColors.bgChassis)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(CowRackColors.borderRail, lineWidth: 1)
        )
        .cornerRadius(8)
    }
}

private struct ModuleFaceplateView: View {
    @EnvironmentObject var vm: RackViewModel
    let module: ModuleInstance

    private var accent: Color { module.type.category.accent }
    private var panelWidth: CGFloat { CGFloat(module.type.hpWidth) * 10.5 }

    var body: some View {
        VStack(spacing: 6) {
            // Header
            HStack(spacing: 4) {
                Circle()
                    .fill(accent)
                    .frame(width: 6, height: 6)
                VStack(alignment: .leading, spacing: 0) {
                    Text(module.type.displayName)
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundColor(CowRackColors.textPrimary)
                        .lineLimit(1)
                    Text(module.type.subtitle)
                        .font(.system(size: 7.5, weight: .medium))
                        .foregroundColor(CowRackColors.textMuted)
                        .lineLimit(1)
                }
                Spacer()
                if module.type != .out {
                    Button(action: { vm.removeModule(id: module.id) }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(CowRackColors.textMuted)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(CowRackColors.bgPanelHeader)

            if module.type == .scope {
                ScopeOledView(samples: vm.scopeSamples, accent: accent)
                    .frame(height: 68)
                    .padding(.horizontal, 8)
            }

            // Knobs grid
            let cols = module.type.params.count > 4 ? 3 : 2
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: cols), spacing: 8) {
                ForEach(module.type.params) { param in
                    RotaryKnob(
                        label: param.label,
                        value: module.params[param.id] ?? param.defaultValue,
                        accent: accent,
                        size: module.type.params.count > 4 ? 34 : 40
                    ) { newValue in
                        vm.updateParam(moduleId: module.id, paramId: param.id, value: newValue)
                    }
                }
            }
            .padding(.horizontal, 6)

            Spacer(minLength: 4)

            // Jack Bay
            HStack(spacing: 6) {
                ForEach(module.type.ports) { port in
                    let isPending = vm.pendingPort?.moduleId == module.id && vm.pendingPort?.portId == port.id
                    let cableColor = vm.isPortConnected(moduleId: module.id, portId: port.id)
                    Button(action: { vm.handlePortTap(moduleId: module.id, port: port) }) {
                        VStack(spacing: 2) {
                            ZStack {
                                Circle()
                                    .fill(port.direction == .output ? accent.opacity(0.22) : Color(hex: 0x0A0C10))
                                    .frame(width: 24, height: 24)
                                Circle()
                                    .stroke(isPending ? Color.white : (cableColor ?? port.kind.color), lineWidth: isPending ? 2.5 : 2)
                                    .frame(width: 24, height: 24)
                                Circle()
                                    .fill(cableColor ?? Color.black)
                                    .frame(width: 9, height: 9)
                            }
                            Text(port.label)
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(port.direction == .output ? accent : CowRackColors.textSecondary)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background(CowRackColors.bgJackBay)
        }
        .frame(width: panelWidth)
        .frame(minHeight: 245)
        .background(CowRackColors.bgPanel)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(CowRackColors.borderHairline, lineWidth: 1)
        )
        .cornerRadius(6)
    }
}

private struct ScopeOledView: View {
    let samples: [Float]
    let accent: Color

    var body: some View {
        Canvas { context, size in
            let midY = size.height / 2
            var path = Path()
            let count = max(1, samples.count)
            for (i, sample) in samples.enumerated() {
                let x = size.width * CGFloat(i) / CGFloat(count - 1)
                let y = midY - CGFloat(sample) * midY * 0.85
                if i == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            context.stroke(path, with: .color(accent), lineWidth: 1.5)
        }
        .background(CowRackColors.bgOled)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(CowRackColors.borderHairline, lineWidth: 1)
        )
        .cornerRadius(4)
    }
}

private struct MiniKeyboardView: View {
    @EnvironmentObject var vm: RackViewModel
    private let notes: [(String, UInt8, Bool)] = [
        ("C4", 60, false), ("C#", 61, true), ("D4", 62, false), ("D#", 63, true),
        ("E4", 64, false), ("F4", 65, false), ("F#", 66, true), ("G4", 67, false),
        ("G#", 68, true), ("A4", 69, false), ("A#", 70, true), ("B4", 71, false),
        ("C5", 72, false)
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(notes, id: \.1) { item in
                    Text(item.0)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(item.2 ? CowRackColors.textPrimary : Color(hex: 0x0A1416))
                        .frame(width: item.2 ? 32 : 42, height: 68)
                        .background(item.2 ? Color(hex: 0x1F2430) : Color(hex: 0xE6E8EE))
                        .cornerRadius(5)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in vm.noteOn(item.1) }
                                .onEnded { _ in vm.noteOff(item.1) }
                        )
                }
            }
            .padding(8)
        }
        .background(CowRackColors.bgRail)
        .overlay(
            Rectangle()
                .fill(CowRackColors.borderRail)
                .frame(height: 1),
            alignment: .top
        )
    }
}

private struct PatchLibrarySheet: View {
    @EnvironmentObject var vm: RackViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List(FactoryPatches.all) { patch in
                Button(action: {
                    vm.loadPatch(patch)
                    dismiss()
                }) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(patch.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(CowRackColors.textPrimary)
                            Spacer()
                            if vm.currentPatch.id == patch.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(CowRackColors.turquoise)
                            }
                        }
                        Text(patch.description)
                            .font(.system(size: 12))
                            .foregroundColor(CowRackColors.textSecondary)
                        Text("\(patch.modules.count) modules • \(patch.cables.count) cables")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(CowRackColors.textMuted)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Factory Racks")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

private struct AddModuleSheet: View {
    @EnvironmentObject var vm: RackViewModel
    @Environment(\.dismiss) var dismiss
    @State private var selectedRow: Int = 0

    var body: some View {
        NavigationView {
            List {
                Picker("Target Row", selection: $selectedRow) {
                    Text("Row 1").tag(0)
                    Text("Row 2").tag(1)
                }
                .pickerStyle(.segmented)

                ForEach(ModuleType.allCases) { type in
                    Button(action: {
                        vm.addModule(type, row: selectedRow)
                        dismiss()
                    }) {
                        HStack {
                            Circle()
                                .fill(type.category.accent)
                                .frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(type.displayName)
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(CowRackColors.textPrimary)
                                Text(type.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundColor(CowRackColors.textSecondary)
                            }
                            Spacer()
                            Text(type.category.rawValue)
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundColor(CowRackColors.textMuted)
                        }
                    }
                }
            }
            .navigationTitle("Add Module")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

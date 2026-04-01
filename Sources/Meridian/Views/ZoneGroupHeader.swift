import SwiftUI
import MeridianCore

// MARK: - Zone Group Header

struct ZoneGroupHeader: View {
    let group: ZoneGroup
    let zoneCount: Int
    let onToggle: () -> Void
    let onRename: (String, String) -> Void

    @State private var isRenaming = false
    @State private var editName: String = ""
    @State private var editEmoji: String = ""

    var body: some View {
        HStack(spacing: 8) {
            Button(action: {
                withAnimation(.spring(duration: 0.25)) {
                    onToggle()
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: group.isCollapsed ? "chevron.right" : "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 12)

                    if isRenaming {
                        TextField("", text: $editEmoji)
                            .textFieldStyle(.plain)
                            .frame(width: 24)
                            .font(.system(size: 14))

                        TextField("Group name", text: $editName)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .onSubmit {
                                commitRename()
                            }
                    } else {
                        Text(group.emoji)
                            .font(.system(size: 14))
                        Text(group.name)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                    }

                    if group.isCollapsed {
                        Text("\(zoneCount)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .glassEffect(.regular.tint(.secondary.opacity(0.15)))
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer()

            if isRenaming {
                Button(action: { commitRename() }) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.green)
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.glass)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            startRenaming()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(group.name) group, \(zoneCount) zone\(zoneCount == 1 ? "" : "s"), \(group.isCollapsed ? "collapsed" : "expanded")")
        .accessibilityAddTraits(.isButton)
    }

    private func startRenaming() {
        editName = group.name
        editEmoji = group.emoji
        isRenaming = true
    }

    private func commitRename() {
        let newName = editName.trimmingCharacters(in: .whitespaces)
        let newEmoji = editEmoji.trimmingCharacters(in: .whitespaces)
        if !newName.isEmpty {
            onRename(newName, newEmoji.isEmpty ? group.emoji : newEmoji)
        }
        isRenaming = false
    }
}

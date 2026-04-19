//
//  TodoListSidebar.swift
//  todo-llist-manager
//

import SwiftUI
import SwiftData

struct TodoListSidebar: View {
    @Binding var selectedID: UUID?
    @Binding var showSettings: Bool
    @Environment(\.modelContext) private var ctx
    @Query(sort: \TodoList.createdAt) private var lists: [TodoList]

    @State private var newName   = ""
    @State private var newType: ListType = .todo
    @State private var isCreating = false
    @FocusState private var isNameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("My Lists")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                // Gear — opens Settings in the detail pane
                Button {
                    showSettings.toggle()
                    if showSettings { isCreating = false }
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 14))
                        .foregroundStyle(showSettings ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 4)

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        isCreating.toggle()
                        newName = ""
                        newType = .todo
                        if isCreating {
                            showSettings = false
                            isNameFocused = true
                        }
                    }
                } label: {
                    Image(systemName: isCreating ? "xmark.circle.fill" : "plus.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.blue)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)

            if isCreating {
                VStack(spacing: 8) {
                    TextField("List name…", text: $newName)
                        .focused($isNameFocused)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .padding(8)
                        .background(Color.primary.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .onSubmit { commitCreate() }

                    HStack(spacing: 6) {
                        typeBtn(.todo,     "Todo",  "checklist")
                        typeBtn(.notebook, "Note",  "note.text")
                    }

                    Button("Create", action: commitCreate)
                        .buttonStyle(.plain)
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(newName.trimmingCharacters(in: .whitespaces).isEmpty
                                    ? Color.primary.opacity(0.05) : Color.blue)
                        .foregroundStyle(newName.trimmingCharacters(in: .whitespaces).isEmpty
                                         ? Color.secondary : Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 10)
            }

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(lists) { list in
                        SidebarRow(
                            list: list,
                            isSelected: list.id == selectedID,
                            onTap: { selectedID = list.id },
                            onDelete: {
                                if selectedID == list.id { selectedID = nil }
                                ctx.delete(list)
                            },
                            onDrop: { droppedItems in
                                guard list.listType == .todo, list.id != selectedID,
                                      let idString = droppedItems.first,
                                      let draggedID = UUID(uuidString: idString) else { return false }
                                
                                guard let selectedList = lists.first(where: { $0.id == selectedID }),
                                      let itemIndex = selectedList.items.firstIndex(where: { $0.id == draggedID }) else { return false }
                                
                                let itemToMove = selectedList.items.remove(at: itemIndex)
                                let maxOrder = list.items.map(\.order).max() ?? -1
                                itemToMove.listID = list.id
                                itemToMove.order = maxOrder + 1
                                list.items.append(itemToMove)
                                
                                let remaining = selectedList.items.filter { $0.id != draggedID }.sorted { $0.order < $1.order }
                                for (i, sortedItem) in remaining.enumerated() {
                                    sortedItem.order = i
                                }
                                return true
                            }
                        )
                    }
                }
                .padding(8)
            }
        }
    }

    @ViewBuilder
    private func typeBtn(_ type: ListType, _ label: String, _ icon: String) -> some View {
        let active = newType == type
        let color: Color = type == .todo ? .blue : .orange
        Button { newType = type } label: {
            Label(label, systemImage: icon)
                .font(.system(size: 11, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
                .background(active ? color.opacity(0.2) : Color.primary.opacity(0.04))
                .foregroundStyle(active ? color : .secondary)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    private func commitCreate() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let list = TodoList(name: name, type: newType)
        ctx.insert(list)
        selectedID = list.id
        isCreating = false
        newName = ""
    }
}

// MARK: - Sidebar Row

struct SidebarRow: View {
    let list: TodoList
    let isSelected: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    let onDrop: ([String]) -> Bool
    @State private var isHovered = false
    @State private var isDropTarget = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: list.listType == .notebook ? "note.text" : "checklist")
                .font(.system(size: 12))
                .foregroundStyle(list.listType == .notebook ? Color.orange : Color.blue)
                .frame(width: 24, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill((list.listType == .notebook ? Color.orange : Color.blue).opacity(0.15))
                )
            Text(list.name)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .primary : .secondary)
                .lineLimit(1)
            Spacer()
            if isHovered {
                Button(action: onDelete) {
                    Image(systemName: "trash").font(.system(size: 11)).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isDropTarget ? Color.accentColor.opacity(0.3) : (isSelected ? Color.accentColor.opacity(0.15) : (isHovered ? Color.primary.opacity(0.06) : .clear)))
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .onHover { isHovered = $0 }
        .contextMenu { Button("Delete", role: .destructive, action: onDelete) }
        .dropDestination(for: String.self) { droppedItems, _ in
            onDrop(droppedItems)
        } isTargeted: { targeted in
            if list.listType == .todo {
                withAnimation(.snappy(duration: 0.2)) { isDropTarget = targeted }
            }
        }
    }
}

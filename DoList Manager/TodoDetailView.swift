//
//  TodoDetailView.swift
//  todo-llist-manager
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct TodoDetailView: View {
    @Bindable var list: TodoList
    @Environment(\.modelContext) private var ctx

    @State private var input = ""
    @State private var draggedItem: TodoItem?

    private var items: [TodoItem] {
        list.items.sorted { $0.order < $1.order }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "checklist")
                    .font(.system(size: 13))
                    .foregroundStyle(.blue)
                    .frame(width: 26, height: 26)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color.blue.opacity(0.15)))
                Text(list.name)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 44)

            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 32, weight: .thin))
                        .foregroundStyle(.tertiary)
                    Text("Add your first task below")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(items) { item in
                            TodoItemRow(item: item, draggedItem: $draggedItem) { ctx.delete(item) }
                                .onDrop(of: [.plainText], delegate: ItemDropDelegate(item: item, items: items, draggedItem: $draggedItem, moveAction: moveItem))
                        }
                    }
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: items.map(\.id))
                    .padding(8)
                }
            }

            HStack(spacing: 10) {
                Image(systemName: "circle")
                    .font(.system(size: 16, weight: .thin))
                    .foregroundStyle(.tertiary)
                TextField("New task, press Return…", text: $input)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .onSubmit { addItem() }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Color.primary.opacity(0.04))
        }
    }

    private func addItem() {
        let text = input.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        let nextOrder = (items.last?.order ?? -1) + 1
        let item = TodoItem(text: text, order: nextOrder, listID: list.id)
        ctx.insert(item)
        list.items.append(item) // Link the relationship manually for safety
        input = ""
    }

    private func moveItem(_ draggedItem: TodoItem, relativeTo targetItem: TodoItem) {
        var sorted = items
        guard let sourceIndex = sorted.firstIndex(where: { $0.id == draggedItem.id }),
              let destIndex = sorted.firstIndex(where: { $0.id == targetItem.id }) else { return }
        
        sorted.remove(at: sourceIndex)
        sorted.insert(draggedItem, at: destIndex)
        
        // Re-assign all orders based on new visual sorting
        for (i, sortedItem) in sorted.enumerated() {
            sortedItem.order = i
        }
    }
}

struct ItemDropDelegate: DropDelegate {
    let item: TodoItem
    let items: [TodoItem]
    @Binding var draggedItem: TodoItem?
    let moveAction: (TodoItem, TodoItem) -> Void
    
    func dropEntered(info: DropInfo) {
        guard let dragged = draggedItem,
              dragged.id != item.id,
              items.contains(where: { $0.id == dragged.id }),
              items.contains(where: { $0.id == item.id }) else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            moveAction(dragged, item)
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
    
    func performDrop(info: DropInfo) -> Bool {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            draggedItem = nil
        }
        return true
    }
}

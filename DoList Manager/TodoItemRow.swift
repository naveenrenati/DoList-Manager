//
//  TodoItemRow.swift
//  todo-llist-manager
//

import SwiftUI

struct TodoItemRow: View {
    @Bindable var item: TodoItem
    @Binding var draggedItem: TodoItem?
    let onDelete: () -> Void
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 10) {
            // Checkbox
            Button {
                item.isDone.toggle()
            } label: {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .light))
                    .foregroundStyle(item.isDone ? Color.green : Color.secondary.opacity(0.7))
            }
            .buttonStyle(.plain)

            // Text stays the same regardless of done state
            Text(item.text)
                .font(.system(size: 14))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if isHovered {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 14))
                    .foregroundStyle(.tertiary)
                    .padding(.trailing, 2)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(isHovered ? Color.primary.opacity(0.05) : .clear)
        )
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .onDrag {
            draggedItem = item
            return NSItemProvider(object: item.id.uuidString as NSString)
        }
        .opacity(draggedItem?.id == item.id ? 0 : 1)
        .contextMenu {
            Button("Delete", role: .destructive, action: onDelete)
        }
    }
}

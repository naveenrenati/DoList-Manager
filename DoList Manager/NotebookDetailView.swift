//
//  NotebookDetailView.swift
//  todo-llist-manager
//

import SwiftUI
import SwiftData

struct NotebookDetailView: View {
    @Bindable var list: TodoList
    @State private var bodyText = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "note.text")
                    .font(.system(size: 13))
                    .foregroundStyle(.orange)
                    .frame(width: 26, height: 26)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color.orange.opacity(0.15)))
                Text(list.name)
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 44)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $bodyText)
                    .font(.system(size: 14))
                    .scrollContentBackground(.hidden)
                    .background(.clear)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .onChange(of: bodyText) { _, newVal in
                        list.notebookText = newVal
                    }

                if bodyText.isEmpty {
                    Text("Start writing…")
                        .font(.system(size: 14))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 17)
                        .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            bodyText = list.notebookText
        }
    }
}

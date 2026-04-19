//
//  Item.swift
//  todo-llist-manager
//

import Foundation
import SwiftData

enum ListType: String, Codable {
    case todo     = "todo"
    case notebook = "notebook"
}

@Model
final class TodoList {
    var id: UUID = UUID()
    var name: String = ""
    // Class-level defaults are required for SwiftData lightweight migration.
    var listTypeRaw: String = "todo"
    var notebookText: String = ""
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade)
    var items: [TodoItem] = []

    var listType: ListType {
        ListType(rawValue: listTypeRaw) ?? .todo
    }

    init(name: String, type: ListType) {
        self.id          = UUID()
        self.name        = name
        self.listTypeRaw = type.rawValue
        self.notebookText = ""
        self.createdAt   = Date()
    }
}

@Model
final class TodoItem {
    var id: UUID = UUID()
    var text: String = ""
    var isDone: Bool = false
    var order: Int = 0
    // Class-level default enables SwiftData lightweight migration.
    var listID: UUID = UUID()

    init(text: String, order: Int, listID: UUID) {
        self.id     = UUID()
        self.text   = text
        self.isDone = false
        self.order  = order
        self.listID = listID
    }
}

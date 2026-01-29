//
//  AdminAdapter.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

/// Каждая таблица предоставляет:
/// - fetch list
/// - row columns
/// - editor fields (key/value)
/// - create / update / delete
@MainActor
protocol AdminAdapter {
    associatedtype Entity: AnyObject

    var columns: [String] { get }
    func fetch(context: ModelContext) throws -> [Entity]

    func id(of entity: Entity) -> String
    func rowValues(of entity: Entity) -> [String]

    func makeDraft(from entity: Entity?) -> AdminDraft
    func apply(draft: AdminDraft, to entity: Entity?, context: ModelContext) throws

    func delete(entity: Entity, context: ModelContext) throws
}

/// Универсальная модель “поле → значение”
struct AdminDraft: Equatable {
    var title: String
    var fields: [AdminField]
}

struct AdminField: Identifiable, Equatable {
    enum Kind: Equatable {
        case text
        case number
        case toggle
        case picker(options: [AdminPickerOption])
    }

    var id: String { key }
    let key: String
    let label: String
    var value: String        
    let kind: Kind
}

struct AdminPickerOption: Identifiable, Equatable {
    let id: String
    let title: String
}

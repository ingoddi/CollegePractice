//
//  AuditLog.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class AuditLog {
    @Attribute(.unique) var id: UUID

    var entity: String        // "Product"
    var entityId: String      // UUID string
    var actionRaw: String     // EntityAction.rawValue
    var details: String?
    var createdAt: Date

    // кто сделал
    var user: User?

    var action: EntityAction {
        get { EntityAction(rawValue: actionRaw) ?? .update }
        set { actionRaw = newValue.rawValue }
    }

    init(entity: String, entityId: String, action: EntityAction, details: String? = nil, user: User?) {
        self.id = UUID()
        self.entity = entity
        self.entityId = entityId
        self.actionRaw = action.rawValue
        self.details = details
        self.user = user
        self.createdAt = Date()
    }
}

//
//  User.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class User {
    @Attribute(.unique) var id: UUID

    @Attribute(.unique) var email: String
    @Attribute(.unique) var phone: String

    var name: String
    var passwordHash: String

    var createdAt: Date
    var updatedAt: Date

    // связи
    var role: RoleEntity?

    @Relationship(deleteRule: .cascade, inverse: \Cart.owner)
    var cart: Cart?

    init(email: String, phone: String, name: String, passwordHash: String, role: RoleEntity?) {
        self.id = UUID()
        self.email = email
        self.phone = phone
        self.name = name
        self.passwordHash = passwordHash
        self.role = role
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

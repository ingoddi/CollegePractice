//
//  Cart.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class Cart {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var updatedAt: Date

    // связи
    var owner: User?

    @Relationship(deleteRule: .cascade, inverse: \CartItem.cart)
    var items: [CartItem]

    init(owner: User?) {
        self.id = UUID()
        self.owner = owner
        self.items = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

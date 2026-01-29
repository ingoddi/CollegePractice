//
//  Order.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class Order {
    @Attribute(.unique) var id: UUID

    var createdAt: Date
    var updatedAt: Date
    var comment: String?

    // связи
    var user: User?
    var status: OrderStatus?

    @Relationship(deleteRule: .cascade, inverse: \OrderItem.order)
    var items: [OrderItem]

    // (опционально) метод оплаты
    var paymentMethod: PaymentMethod?

    init(user: User?, status: OrderStatus?, comment: String? = nil) {
        self.id = UUID()
        self.user = user
        self.status = status
        self.comment = comment
        self.items = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

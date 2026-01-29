//
//  OrderItem.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class OrderItem {
    @Attribute(.unique) var id: UUID

    var quantity: Int
    var unitPrice: Decimal // цена на момент заказа

    // связи
    var order: Order?
    var product: Product?

    init(order: Order?, product: Product?, quantity: Int, unitPrice: Decimal) {
        self.id = UUID()
        self.order = order
        self.product = product
        self.quantity = quantity
        self.unitPrice = unitPrice
    }
}

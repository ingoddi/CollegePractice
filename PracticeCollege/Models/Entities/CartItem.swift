//
//  CartItem.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class CartItem {
    @Attribute(.unique) var id: UUID
    var quantity: Int

    // связи
    var cart: Cart?
    var product: Product?

    init(cart: Cart?, product: Product?, quantity: Int) {
        self.id = UUID()
        self.cart = cart
        self.product = product
        self.quantity = quantity
    }
}

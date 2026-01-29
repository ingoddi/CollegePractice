//
//  PracticeCollegeApp.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//

import SwiftUI
import SwiftData

@main
struct PracticeCollegeApp: App {
    @StateObject private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(session)
        }
        .modelContainer(for: [
            User.self, RoleEntity.self,
            Country.self, Manufacturer.self,
            DimensionPreset.self, ProductCategory.self,
            Product.self,
            Cart.self, CartItem.self,
            OrderStatus.self, Order.self, OrderItem.self,
            PaymentMethod.self, AuditLog.self
        ])
    }
}






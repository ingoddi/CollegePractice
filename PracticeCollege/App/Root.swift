//
//  Root.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//

import SwiftUI
import SwiftData

struct RootContainerView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var session: SessionStore

    @State private var didInit = false

    var body: some View {
        AppRootView()
            .task {
                guard !didInit else { return }
                didInit = true

                do {
                    try DatabaseWorker(context: context).initFromJSONIfNeeded()
                    try context.save()
                } catch {
                    print("Seed error:", error)
                }
            }
    }
}


struct AppRootView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        if session.currentUserId == nil {
            AuthView()
                .environmentObject(session)
        } else {
            TabRootView()
                .environmentObject(session)
        }
    }
}

struct TabRootView: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.modelContext) private var context
    @Query private var users: [User]
    @Query private var carts: [Cart]

    private var currentUser: User? {
        guard let id = session.currentUserId else { return nil }
        return users.first(where: { $0.id == id })
    }

    private var cartBadge: Int {
        guard let user = currentUser else { return 0 }
        guard let cart = user.cart ?? carts.first(where: { $0.owner?.id == user.id }) else { return 0 }
        return cart.items.reduce(0) { $0 + $1.quantity }
    }

    var body: some View {
        TabView {
            CatalogView()
                .tabItem {
                    Label("Каталог", systemImage: "square.grid.2x2")
                }

            CartView()
                .tabItem {
                    Label("Корзина", systemImage: "cart")
                }
                .badge(cartBadge)

            ProfileView()
                .environmentObject(session)
                .tabItem {
                    Label("Профиль", systemImage: "person.crop.circle")
                }
        }
    }
}

//
//  AdminEntityKind.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

enum AdminEntityKind: String, CaseIterable, Identifiable {
    case orders
    case users
    case countries
    case manufacturers
    case categories
    case dimensions
    case roles
    case statuses
    case paymentMethods
    case carts
    case orderItems
    case auditLogs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .orders: return "Заказы"
        case .users: return "Пользователи"
        case .countries: return "Страны"
        case .manufacturers: return "Производители"
        case .categories: return "Категории"
        case .dimensions: return "Габариты"
        case .roles: return "Роли"
        case .statuses: return "Статусы"
        case .paymentMethods: return "Оплата"
        case .carts: return "Корзины"
        case .orderItems: return "OrderItems"
        case .auditLogs: return "AuditLog"
        }
    }

    var icon: String {
        switch self {
        case .orders: return "doc.text.fill"
        case .users: return "person.2.fill"
        case .countries: return "globe.europe.africa.fill"
        case .manufacturers: return "building.2.fill"
        case .categories: return "tag.fill"
        case .dimensions: return "ruler.fill"
        case .roles: return "lock.shield.fill"
        case .statuses: return "checklist"
        case .paymentMethods: return "creditcard.fill"
        case .carts: return "cart.fill"
        case .orderItems: return "list.bullet.rectangle.portrait.fill"
        case .auditLogs: return "doc.append.fill"
        }
    }

    /// По ТЗ: менеджеру нельзя Users
    func isAllowedForManager() -> Bool {
        self != .users
    }
}

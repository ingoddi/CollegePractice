//
//  SeedDataDTO.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

struct SeedDataDTO: Codable {
    var roles: [RoleDTO]
    var countries: [CountryDTO]
    var manufacturers: [ManufacturerDTO]
    var dimensionPresets: [DimensionPresetDTO]
    var categories: [CategoryDTO]
    var orderStatuses: [OrderStatusDTO]
    var paymentMethods: [PaymentMethodDTO]
    var products: [ProductDTO]
    var users: [UserDTO]
    var cartItems: [CartItemDTO]
    var orders: [OrderDTO]
}

struct RoleDTO: Codable { let code: String; let title: String; let rank: Int }
struct CountryDTO: Codable { let code: String; let name: String }
struct ManufacturerDTO: Codable { let name: String; let website: String?; let countryCode: String? }

struct DimensionPresetDTO: Codable {
    let code: String
    let title: String
    let lengthCm: Double
    let widthCm: Double
    let heightCm: Double
    let weightKg: Double
}

struct CategoryDTO: Codable {
    let name: String
    let parentName: String?
}

struct OrderStatusDTO: Codable { let code: String; let title: String; let rank: Int }
struct PaymentMethodDTO: Codable { let code: String; let title: String }

struct ProductDTO: Codable {
    let sku: String
    let name: String
    let description: String?
    let price: Double
    let oldPrice: Double?
    let discountPercent: Int?
    let imageURL: String?
    let manufacturerName: String?
    let countryCode: String?
    let dimensionCode: String?
    let categoryName: String?
    let isActive: Bool
}

struct UserDTO: Codable {
    let email: String
    let phone: String
    let name: String
    let password: String
    let roleCode: String
}

struct CartItemDTO: Codable {
    let userEmail: String
    let productSku: String
    let quantity: Int
}

struct OrderDTO: Codable {
    let userEmail: String
    let statusCode: String
    let paymentMethodCode: String?
    let comment: String?
    let items: [OrderItemDTO]
}

struct OrderItemDTO: Codable {
    let productSku: String
    let quantity: Int
    let unitPrice: Double?
}

//
//  Product.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class Product {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var sku: String

    var name: String
    var productDescription: String?

    var price: Decimal
    var oldPrice: Decimal?
    var discountPercent: Int?

    /// Local image in Documents (/ProductImages/..)
    var imagePath: String?

    /// Remote image URL for AsyncImage
    var imageURL: String?

    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    var manufacturer: Manufacturer?
    var countryOfOrigin: Country?
    var dimensionPreset: DimensionPreset?
    var category: ProductCategory?

    init(
        sku: String,
        name: String,
        productDescription: String? = nil,
        price: Decimal,
        oldPrice: Decimal? = nil,
        discountPercent: Int? = nil,
        imagePath: String? = nil,
        imageURL: String? = nil,
        isActive: Bool = true,
        manufacturer: Manufacturer? = nil,
        countryOfOrigin: Country? = nil,
        dimensionPreset: DimensionPreset? = nil,
        category: ProductCategory? = nil
    ) {
        self.id = UUID()
        self.sku = sku
        self.name = name
        self.productDescription = productDescription
        self.price = price
        self.oldPrice = oldPrice
        self.discountPercent = discountPercent
        self.imagePath = imagePath
        self.imageURL = imageURL
        self.isActive = isActive
        self.manufacturer = manufacturer
        self.countryOfOrigin = countryOfOrigin
        self.dimensionPreset = dimensionPreset
        self.category = category
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

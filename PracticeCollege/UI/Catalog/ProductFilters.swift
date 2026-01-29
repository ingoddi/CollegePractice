//
//  ProductFilters.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

struct ProductFilters: Equatable {
    var minPrice: Double?
    var maxPrice: Double?

    var onlyAbove1000: Bool = false

    var country: Country?
    var manufacturer: Manufacturer?
    var category: ProductCategory?
    var dimensionPreset: DimensionPreset?

    mutating func reset() {
        minPrice = nil
        maxPrice = nil
        onlyAbove1000 = false
        country = nil
        manufacturer = nil
        category = nil
        dimensionPreset = nil
    }
}

enum ProductSort: String, CaseIterable {
    case `default` = "По умолчанию"
    case priceAsc = "Цена ↑"
    case priceDesc = "Цена ↓"
    case nameAsc = "Название A→Z"
    case nameDesc = "Название Z→A"
}

//
//  ProductCategory.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class ProductCategory {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var name: String

    var parent: ProductCategory?

    init(name: String, parent: ProductCategory? = nil) {
        self.id = UUID()
        self.name = name
        self.parent = parent
    }
}

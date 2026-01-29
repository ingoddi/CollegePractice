//
//  Manufacturer.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class Manufacturer {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var name: String

    var website: String?
    var country: Country?

    init(name: String, website: String? = nil, country: Country? = nil) {
        self.id = UUID()
        self.name = name
        self.website = website
        self.country = country
    }
}

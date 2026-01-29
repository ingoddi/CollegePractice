//
//  Country.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class Country {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var code: String // "DE"
    var name: String                    // "Germany"

    init(code: String, name: String) {
        self.id = UUID()
        self.code = code
        self.name = name
    }
}

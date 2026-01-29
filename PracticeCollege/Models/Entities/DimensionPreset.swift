//
//  DimensionPreset.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class DimensionPreset {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var code: String // "compact", "standard", ...
    var title: String

    var lengthCm: Double
    var widthCm: Double
    var heightCm: Double
    var weightKg: Double

    init(
        code: String,
        title: String,
        lengthCm: Double,
        widthCm: Double,
        heightCm: Double,
        weightKg: Double
    ) {
        self.id = UUID()
        self.code = code
        self.title = title
        self.lengthCm = lengthCm
        self.widthCm = widthCm
        self.heightCm = heightCm
        self.weightKg = weightKg
    }
}

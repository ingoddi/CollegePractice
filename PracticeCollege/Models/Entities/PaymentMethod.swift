//
//  PaymentMethod.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class PaymentMethod {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var code: String   // "cash", "card", ...
    var title: String

    init(code: String, title: String) {
        self.id = UUID()
        self.code = code
        self.title = title
    }
}

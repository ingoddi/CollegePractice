//
//  OrderStatus.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class OrderStatus {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var code: String   // "new", "paid", ...
    var title: String
    var rank: Int

    init(code: String, title: String, rank: Int) {
        self.id = UUID()
        self.code = code
        self.title = title
        self.rank = rank
    }
}

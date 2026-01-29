//
//  RoleEntity.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@Model
final class RoleEntity {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var code: String   // "user" / "manager" / "admin"
    var title: String                      // "Пользователь" и т.д.
    var rank: Int                          // 10/20/30

    init(code: String, title: String, rank: Int) {
        self.id = UUID()
        self.code = code
        self.title = title
        self.rank = rank
    }
}

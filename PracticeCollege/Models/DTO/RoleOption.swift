//
//  RoleOption.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

struct RoleOption: Identifiable, Equatable {
    let code: String
    let title: String
    let rank: Int
    var id: String { code }
}

struct LoginResult {
    let user: User
    let effectiveRole: RoleEntity
}

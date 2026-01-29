//
//  AppColor.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//

import SwiftUI

enum AppColor: String {
    // Base
    case background
    case surface
    case surface2
    case textPrimary
    case textSecondary
    case border

    // Brand / accents
    case accent
    case accent2
    case success
    case warning
    case danger

    var color: Color {
        switch self {
        case .background:     return Color(red: 0.06, green: 0.07, blue: 0.09) // почти черный
        case .surface:        return Color(red: 0.10, green: 0.11, blue: 0.14) // карточки
        case .surface2:       return Color(red: 0.14, green: 0.15, blue: 0.19) // поля ввода

        case .textPrimary:    return Color.white
        case .textSecondary:  return Color.white.opacity(0.70)
        case .border:         return Color.white.opacity(0.12)

        case .accent:         return Color(red: 0.35, green: 0.56, blue: 1.00) // голубой
        case .accent2:        return Color(red: 0.63, green: 0.38, blue: 1.00) // фиолетовый

        case .success:        return Color(red: 0.18, green: 0.80, blue: 0.44)
        case .warning:        return Color(red: 1.00, green: 0.75, blue: 0.10)
        case .danger:         return Color(red: 1.00, green: 0.35, blue: 0.33)
        }
    }
}

extension Color {
    static func app(_ c: AppColor) -> Color { c.color }
}

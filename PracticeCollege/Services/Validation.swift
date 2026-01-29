//
//  Validation.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

enum Validation {
    static func isValidEmail(_ s: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return s.range(of: pattern, options: .regularExpression) != nil
    }

    static func normalizePhone(_ s: String) -> String {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = trimmed.enumerated().filter { idx, ch in
            ch.isNumber || (idx == 0 && ch == "+")
        }.map(\.element)
        return String(allowed)
    }

    static func isValidPhone(_ s: String) -> Bool {
        let n = normalizePhone(s)
        let digits = n.filter(\.isNumber)
        return digits.count >= 10 && digits.count <= 15
    }

    static func isValidPassword(_ s: String) -> Bool {
        s.count >= 8
    }

    static func nonEmpty(_ s: String) -> Bool {
        !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

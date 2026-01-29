//
//  AuthError.swift
//  PracticeCollege
//
//  Created by Assistant on 28.01.2026.
//

import Foundation

enum AuthError: Error, LocalizedError, Equatable {
    case invalidInput(String)
    case userAlreadyExists
    case wrongCredentials

    var errorDescription: String? {
        switch self {
        case .invalidInput(let message):
            return message
        case .userAlreadyExists:
            return "Пользователь с такими данными уже существует."
        case .wrongCredentials:
            return "Неверные учетные данные."
        }
    }
}

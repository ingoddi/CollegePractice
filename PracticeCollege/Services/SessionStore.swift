//
//  SessionStore.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Combine
import SwiftUI

@MainActor
final class SessionStore: ObservableObject {
    @AppStorage("currentUserId") private var storedUserId: String?
    @AppStorage("effectiveRoleCode") private var storedRoleCode: String = "guest"

    @Published private(set) var currentUserId: UUID?
    @Published private(set) var effectiveRoleCode: String = "guest" // guest/user/manager/admin

    init() {
        if let idStr = storedUserId, let id = UUID(uuidString: idStr) {
            self.currentUserId = id
        } else {
            self.currentUserId = nil
        }
        self.effectiveRoleCode = storedRoleCode
    }

    func signIn(user: User, asRoleCode: String) {
        currentUserId = user.id
        effectiveRoleCode = asRoleCode
        storedUserId = user.id.uuidString
        storedRoleCode = asRoleCode
    }

    func signOut() {
        currentUserId = nil
        effectiveRoleCode = "guest"
        storedUserId = nil
        storedRoleCode = "guest"
    }
}

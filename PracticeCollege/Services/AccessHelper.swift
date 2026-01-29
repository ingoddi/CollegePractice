//
//  Access.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation

enum Access {
    static func isManagerOrAdmin(session: SessionStore) -> Bool {
        session.effectiveRoleCode == "manager" || session.effectiveRoleCode == "admin"
    }

    static func isAdmin(session: SessionStore) -> Bool {
        session.effectiveRoleCode == "admin"
    }

    static func isUser(session: SessionStore) -> Bool {
        session.effectiveRoleCode == "user"
    }
}

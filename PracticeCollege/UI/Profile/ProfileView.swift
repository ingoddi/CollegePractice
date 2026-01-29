//
//  ProfileView.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import SwiftUI
import SwiftData

struct ProfileView: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.modelContext) private var context
    @Query private var users: [User]

    var body: some View {
        ZStack {
            Color.app(.background).ignoresSafeArea()

            if let user = currentUser {
                VStack(spacing: 16) {
                    Spacer().frame(height: 20)

                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 88, weight: .semibold))
                        .foregroundStyle(Color.app(.textSecondary))

                    VStack(spacing: 6) {
                        Text(user.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.app(.textPrimary))

                        Text(user.email)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.app(.textSecondary))

                        Text(user.role?.title ?? "Пользователь")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.app(.surface))
                            .clipShape(Capsule())
                            .foregroundStyle(Color.app(.textPrimary))
                    }

                    Button {
                        session.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Выйти")
                                .font(.system(size: 16, weight: .semibold))
                            Spacer()
                        }
                        .padding(.vertical, 12)
                        .background(Color.app(.surface))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(Color.app(.textPrimary))
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 16)
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.exclamationmark")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(Color.app(.textSecondary))
                    Text("Нет активного пользователя")
                        .foregroundStyle(Color.app(.textPrimary))
                        .font(.system(size: 16, weight: .semibold))
                }
            }
        }
    }

    private var currentUser: User? {
        guard let id = session.currentUserId else { return nil }
        return users.first(where: { $0.id == id })
    }
}

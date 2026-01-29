//
//  SearchBar.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    let placeholder: String
    
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.app(.textSecondary))

            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .foregroundStyle(Color.app(.textPrimary))
                .focused($isFocused)
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                    isFocused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.app(.textSecondary))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.app(.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.app(.border), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
    }
}

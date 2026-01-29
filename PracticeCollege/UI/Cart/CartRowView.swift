//
//  CartRowView.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import SwiftUI

struct CartRowView: View {
    let item: CartItem

    var body: some View {
        HStack(spacing: 12) {
            image

            VStack(alignment: .leading, spacing: 6) {
                Text(item.product?.name ?? "Товар")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.app(.textPrimary))
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text("\(formatMoney(unitPrice)) × \(item.quantity)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.app(.textSecondary))

                    Spacer()

                    Text(formatMoney(lineTotal))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.app(.textPrimary))
                }
            }

        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.app(.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.app(.border), lineWidth: 1)
                )
        )
    }

    private var unitPrice: Decimal {
        item.product?.price ?? .zero
    }

    private var lineTotal: Decimal {
        unitPrice * Decimal(item.quantity)
    }

    private var image: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.app(.surface2))

            AsyncImage(url: URL(string: item.product?.imageURL ?? "")) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Image(systemName: "photo")
                        .foregroundStyle(Color.app(.textSecondary))
                @unknown default:
                    EmptyView()
                }
            }
            .clipped()
        }
        .frame(width: 54, height: 54)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func formatMoney(_ value: Decimal) -> String {
        let dbl = NSDecimalNumber(decimal: value).doubleValue
        return String(format: "%.0f ₽", dbl)
    }
}

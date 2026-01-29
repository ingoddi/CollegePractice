import SwiftUI

struct ProductCardView: View {
    let product: Product
    let canEdit: Bool
    let onAddToCart: () -> Void
    let onEdit: () -> Void
    let onQuantityChange: (Int) -> Void
    init(product: Product, canEdit: Bool, onAddToCart: @escaping () -> Void, onEdit: @escaping () -> Void, onQuantityChange: @escaping (Int) -> Void = { _ in }) {
        self.product = product
        self.canEdit = canEdit
        self.onAddToCart = onAddToCart
        self.onEdit = onEdit
        self.onQuantityChange = onQuantityChange
    }
    @State private var quantity: Int = 0
    @State private var tapBounce: CGFloat = 1.0
    @State private var minusPressed: Bool = false
    @State private var plusPressed: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            imageBlock
                .padding(4)
                .overlay {
                    VStack {
                        HStack {
                           Spacer()
                            
                            if isHighPrice {
                                Text("🔥 1000+")
                                    .font(.system(size: 12, weight: .bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.app(.warning))
                                    .foregroundStyle(.black)
                                    .clipShape(Capsule())
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                    .padding(10)
                            }
                        }
                        Spacer()
                    }
                    .padding(4)
                }

            VStack(alignment: .leading, spacing: 12) {
                Text(product.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.app(.textPrimary))
                    .lineLimit(2)

                if let desc = product.productDescription, !desc.isEmpty {
                    Text(desc)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.app(.textSecondary))
                        .lineLimit(2)
                }

                criteriaRow

                Spacer()
                
                priceRow

                ZStack {
                    if quantity == 0 {
                        Button(action: {
                            tapBounce = 0.9
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                quantity = 1
                            }
                            onAddToCart()
                            onQuantityChange(quantity)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                                tapBounce = 1.0
                            }
                        }) {
                            HStack {
                                Spacer()
                                Text("В корзину")
                                    .font(.system(size: 14, weight: .semibold))
                                Spacer()
                            }
                            .padding(.vertical, 10)
                            .background(Color.app(.surface2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.app(.border), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .frame(height: 40)
                        }
                        .buttonStyle(.plain)
                        .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                    } else {
                        HStack(spacing: 0) {
                            Button(action: {
                                minusPressed = true
                                withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                                    if quantity > 1 {
                                        quantity -= 1
                                    } else {
                                        quantity = 0
                                    }
                                }
                                onQuantityChange(quantity)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                                    minusPressed = false
                                }
                            }) {
                                Text("-")
                                    .font(.system(size: 18, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .scaleEffect(minusPressed ? 0.9 : 1.0)
                                    .animation(.spring(response: 0.2, dampingFraction: 0.6), value: minusPressed)
                            }
                            .buttonStyle(.plain)

                            Text("\(quantity)")
                                .font(.system(size: 14, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .animation(.easeInOut(duration: 0.15), value: quantity)

                            Button(action: {
                                plusPressed = true
                                withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                                    quantity += 1
                                }
                                onQuantityChange(quantity)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                                    plusPressed = false
                                }
                            }) {
                                Text("+")
                                    .font(.system(size: 18, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .scaleEffect(plusPressed ? 0.9 : 1.0)
                                    .animation(.spring(response: 0.2, dampingFraction: 0.6), value: plusPressed)
                            }
                            .buttonStyle(.plain)
                        }
                        .background(Color.app(.surface2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .frame(height: 40)
                        .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .scale.combined(with: .opacity)))
                    }
                }
                .animation(.spring(response: 0.25, dampingFraction: 0.85, blendDuration: 0.2), value: quantity)

                if canEdit {
                    Button(action: onEdit) {
                        HStack {
                            Spacer()
                            Text("Редактировать")
                                .font(.system(size: 13, weight: .semibold))
                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .background(Color.app(.surface))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.app(.accent).opacity(0.55), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.app(.surface))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(borderColorForHighPrice, lineWidth: 3)
                )
        )
    }

    // MARK: - Blocks

    private var imageBlock: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.app(.surface2))

            AsyncImage(url: URL(string: product.imageURL ?? "")) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Image(systemName: "photo")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Color.app(.textSecondary))
                @unknown default:
                    EmptyView()
                }
            }
            .clipped()
        }
        .frame(height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var criteriaRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if let manufacturer = product.manufacturer?.name {
                    pill(text: manufacturer)
                }
                if let country = product.countryOfOrigin?.code {
                    pill(text: country)
                }
            }

            if let dim = product.dimensionPreset {
                pill(text: "\(dim.title): \(formatDim(dim))")
            }
        }
    }

    private var priceRow: some View {
        HStack(spacing: 8) {
            Text(formatMoney(product.price))
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.app(.textPrimary))
            
            if let old = product.oldPrice, let percent = product.discountPercent {
                Text(formatMoney(old))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.app(.textSecondary))
                    .strikethrough(true)

                Text("-\(percent)%")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.app(.success))
            }
        }
        .padding(.leading, 16)
    }

    // MARK: - Helpers

    private func pill(text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(Color.app(.textSecondary))
            .padding(.horizontal, 4)
            .padding(.vertical, 5)
            .background(Color.app(.background).opacity(0.35))
            .clipShape(Capsule())
    }

    private var isHighPrice: Bool {
        NSDecimalNumber(decimal: product.price).doubleValue > 1000.0
    }

    private var borderColorForHighPrice: Color {
        isHighPrice ? Color.app(.warning).opacity(0.6) : Color.app(.border)
    }

    private func formatMoney(_ value: Decimal) -> String {
        let dbl = NSDecimalNumber(decimal: value).doubleValue
        return String(format: "%.0f ₽", dbl)
    }

    private func formatDim(_ d: DimensionPreset) -> String {
        "\(Int(d.lengthCm))×\(Int(d.widthCm))×\(Int(d.heightCm))"
    }
}


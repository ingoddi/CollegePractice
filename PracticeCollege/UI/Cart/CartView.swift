//
//  CartView.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import SwiftUI
import SwiftData
import Foundation

struct CartView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var session: SessionStore

    @Query private var users: [User]
    @Query private var carts: [Cart]
    @Query private var statuses: [OrderStatus]

    @State private var shareURL: URL?
    @State private var showShare = false
    @State private var errorText: String?
    @State private var isProcessingOrder = false
    @State private var orderSuccess = false
    @State private var generatedFileURL: URL?

    var body: some View {
        ZStack {
            Color.app(.background).ignoresSafeArea()

            VStack(spacing: 12) {
                header

                if let cart = currentCart, !cart.items.isEmpty {
                    list(cart: cart)
                    checkoutBar(cart: cart)
                } else {
                    emptyState
                }
            }
            .padding(.top, 12)

            if isProcessingOrder {
                Color.black.opacity(0.2).ignoresSafeArea()
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(.circular)
                    Text("Оформляем заказ...")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.app(.textPrimary))
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.app(.surface))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )
                .padding(40)
            } else if orderSuccess {
                Color.black.opacity(0.2).ignoresSafeArea()
                VStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.app(.success))
                    Text("Заказ успешно оформлен")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.app(.textPrimary))

                    HStack(spacing: 10) {
                        Button {
                            orderSuccess = false
                        } label: {
                            Text("Закрыть")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color.app(.textPrimary))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.app(.surface2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.app(.border), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)

                        if let url = generatedFileURL {
                            ShareLink(item: url) {
                                Text("Скачать чек")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Color.app(.textPrimary))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.app(.surface2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.app(.border), lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        } 
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.app(.surface))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )
                .padding(40)
            }
        }
        .alert("Ошибка", isPresented: Binding(get: { errorText != nil }, set: { _ in errorText = nil })) {
            Button("Ок", role: .cancel) {}
        } message: {
            Text(errorText ?? "")
        }
    }

    // MARK: - UI

    private var header: some View {
        HStack {
            Text("Корзина")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.app(.textPrimary))
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private func list(cart: Cart) -> some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(cart.items) { item in
                    HStack(alignment: .center, spacing: 12) {
                        AsyncImage(url: URL(string: item.product?.imageURL ?? "")) { phase in
                            switch phase {
                            case .empty: ProgressView()
                            case .success(let image): image.resizable().aspectRatio(contentMode: .fill)
                            case .failure: Image(systemName: "photo").font(.system(size: 20, weight: .medium)).foregroundStyle(Color.app(.textSecondary))
                            @unknown default: EmptyView()
                            }
                        }
                        .frame(width: 56, height: 56)
                        .background(Color.app(.surface2))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.product?.name ?? "Товар")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color.app(.textPrimary))
                                .lineLimit(2)

                            let unit = item.product?.price ?? .zero
                            let lineTotal = unit * Decimal(item.quantity)
                            Text("\(formatMoney(unit)) × \(item.quantity) = \(formatMoney(lineTotal))")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.app(.textSecondary))
                        }
                        Spacer()

                        HStack(spacing: 8) {
                            Button {
                                decrement(item)
                            } label: {
                                Text("-")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(Color.app(.textPrimary))
                                    .frame(width: 34, height: 34)
                                    .background(Color.app(.surface2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.app(.border), lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)

                            Text("\(item.quantity)")
                                .font(.system(size: 14, weight: .semibold))
                                .frame(minWidth: 28)
                                .foregroundStyle(Color.app(.textPrimary))

                            Button {
                                increment(item)
                            } label: {
                                Text("+")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(Color.app(.textPrimary))
                                    .frame(width: 34, height: 34)
                                    .background(Color.app(.surface2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.app(.border), lineWidth: 1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.app(.surface))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.app(.border), lineWidth: 1)
                            )
                    )
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: cart.items.count)
            .padding(.vertical, 6)
        }
    }

    private func checkoutBar(cart: Cart) -> some View {
        let total = cartTotal(cart)

        return VStack(spacing: 10) {
            Divider().opacity(0.2)

            Button {
                isProcessingOrder = true
                orderSuccess = false
                errorText = nil
                Task {
                    do {
                        let prepared = try await MainActor.run { try prepareOrderData(from: cart) }
                        let url: URL? = try await withCheckedThrowingContinuation { continuation in
                            DispatchQueue.global(qos: .userInitiated).async {
                                do {
                                    let tempURL = try PDFGenerator.generateOrderPDF(items: prepared.items, total: prepared.total)
                                    let fileURL = try movePDFToSafeLocation(tempURL)
                                    continuation.resume(returning: fileURL)
                                } catch {
                                    continuation.resume(throwing: error)
                                }
                            }
                        }
                        try await Task.sleep(nanoseconds: 2_000_000_000) // 2.0s
                        await MainActor.run {
                            self.generatedFileURL = url
                            self.isProcessingOrder = false
                            self.orderSuccess = (url != nil)
                        }
                    } catch {
                        await MainActor.run {
                            self.isProcessingOrder = false
                            self.orderSuccess = false
                            self.errorText = error.localizedDescription
                        }
                    }
                }
            } label: {
                HStack {
                    Text("Сделать заказ")
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Text(formatMoney(total))
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(Color.app(.textPrimary))
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.app(.accent), Color.app(.accent2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 16)
            }
            .buttonStyle(.plain)

            Spacer().frame(height: 8)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "cart")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.app(.textSecondary))
            Text("Корзина пуста")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.app(.textPrimary))
            Text("Добавьте товары из каталога")
                .font(.system(size: 13))
                .foregroundStyle(Color.app(.textSecondary))
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Data helpers

    private var currentUser: User? {
        guard let id = session.currentUserId else { return nil }
        return users.first(where: { $0.id == id })
    }

    private var currentCart: Cart? {
        guard let userId = session.currentUserId else { return nil }
        return carts.first(where: { $0.owner?.id == userId }) ?? currentUser?.cart
    }

    private func cartTotal(_ cart: Cart) -> Decimal {
        cart.items.reduce(Decimal.zero) { acc, item in
            let price = item.product?.price ?? .zero
            return acc + price * Decimal(item.quantity)
        }
    }

    private func formatMoney(_ value: Decimal) -> String {
        let dbl = NSDecimalNumber(decimal: value).doubleValue
        return String(format: "%.0f ₽", dbl)
    }

    private func increment(_ item: CartItem) {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
            item.quantity += 1
            item.cart?.updatedAt = Date()
            do { try context.save() } catch { print("increment error:", error) }
        }
    }

    private func decrement(_ item: CartItem) {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
            if item.quantity > 1 {
                item.quantity -= 1
                item.cart?.updatedAt = Date()
                do { try context.save() } catch { print("decrement error:", error) }
            } else {
                if let cart = item.cart, let index = cart.items.firstIndex(of: item) {
                    cart.items.remove(at: index)
                }
                context.delete(item)
                do {
                    try context.save()
                } catch {
                    print("delete item error:", error)
                }
            }
        }
    }

    // MARK: - Order + PDF + Share

    @MainActor
    private func prepareOrderData(from cart: Cart) throws -> (items: [PDFOrderItem], total: Decimal) {
        guard let user = currentUser else {
            throw NSError(domain: "CartView", code: 1, userInfo: [NSLocalizedDescriptionKey: "Нет активного пользователя."])
        }
        let status = try ensureOrderStatus(code: "new", title: "Новый", rank: 10)
        let order = Order(user: user, status: status, comment: nil)
        context.insert(order)

        var pdfItems: [PDFOrderItem] = []
        for cartItem in cart.items {
            guard let product = cartItem.product else { continue }
            let unit = product.price
            let oi = OrderItem(order: order, product: product, quantity: cartItem.quantity, unitPrice: unit)
            context.insert(oi)
            order.items.append(oi)
            pdfItems.append(PDFOrderItem(name: product.name, quantity: cartItem.quantity, unitPrice: unit))
        }
        let total = cartTotal(cart)

        // Animate cart clearing
        try awaitMainAnimation {
            cart.items.removeAll()
        }
        for item in cart.items { context.delete(item) }
        cart.updatedAt = Date()

        try context.save()
        return (pdfItems, total)
    }

    private func movePDFToSafeLocation(_ tempURL: URL) throws -> URL {
        let appSupport = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let pdfDir = appSupport.appendingPathComponent("PDF", isDirectory: true)
        if !FileManager.default.fileExists(atPath: pdfDir.path) {
            try FileManager.default.createDirectory(at: pdfDir, withIntermediateDirectories: true)
        }
        let targetURL = pdfDir.appendingPathComponent("order-\(UUID().uuidString).pdf")
        if FileManager.default.fileExists(atPath: targetURL.path) {
            try FileManager.default.removeItem(at: targetURL)
        }
        try FileManager.default.copyItem(at: tempURL, to: targetURL)
        return targetURL
    }

    @discardableResult private func createOrderAndSharePDF(from cart: Cart) -> URL? {
        do {
            // Prepare data on main actor
            let prepared = try prepareOrderData(from: cart)
            // Generate PDF off the main thread
            let tempURL = try PDFGenerator.generateOrderPDF(items: prepared.items, total: prepared.total)
            // Move to persistent location
            let fileURL = try movePDFToSafeLocation(tempURL)
            return fileURL
        } catch {
            isProcessingOrder = false
            orderSuccess = false
            errorText = error.localizedDescription
            return nil
        }
    }

    private func ensureOrderStatus(code: String, title: String, rank: Int) throws -> OrderStatus {
        if let existing = statuses.first(where: { $0.code == code }) {
            return existing
        }
        let st = OrderStatus(code: code, title: title, rank: rank)
        context.insert(st)
        return st
    }

    // Helper to run an animated update on main actor
    @MainActor
    private func awaitMainAnimation(_ updates: @escaping () -> Void) throws {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            updates()
        }
    }
}


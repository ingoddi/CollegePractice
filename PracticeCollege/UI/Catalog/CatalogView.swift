import SwiftUI
import SwiftData

struct CatalogView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var session: SessionStore

    @Query(filter: #Predicate<Product> { $0.isActive == true },
           sort: [SortDescriptor(\Product.name, order: .forward)])
    private var products: [Product]

    @Query private var users: [User]
    @Query private var carts: [Cart]

    @State private var searchText: String = ""
    @State private var filters = ProductFilters()
    @State private var sort = ProductSort.default

    @Query(sort: [SortDescriptor(\Country.name)]) private var countries: [Country]
    @Query(sort: [SortDescriptor(\Manufacturer.name)]) private var manufacturers: [Manufacturer]
    @Query(sort: [SortDescriptor(\ProductCategory.name)]) private var categories: [ProductCategory]
    @Query(sort: [SortDescriptor(\DimensionPreset.title)]) private var dimensions: [DimensionPreset]

    @State private var editingProduct: Product?
    @State private var showProductEditor = false
    @State private var createNewProduct = false

    private let grid = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.app(.background).ignoresSafeArea()

            VStack(spacing: 10) {
                topBar
                headerBar

                ScrollView {
                    LazyVGrid(columns: grid, spacing: 12) {
                        ForEach(filteredAndSortedProducts) { product in
                            ProductCardView(
                                product: product,
                                canEdit: canManage, 
                                onAddToCart: { addToCart(product) },
                                onEdit: {
                                    editingProduct = product
                                    createNewProduct = false
                                    showProductEditor = true
                                },
                                onQuantityChange: { newQty in setQuantity(for: product, to: newQty) }
                            )
                            .frame(height: 450)
                            .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 12)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .sheet(isPresented: $showProductEditor) {
            ProductEditorView(
                product: editingProduct,
                isNew: createNewProduct,
                canDelete: isAdmin
            )
        }
        .simultaneousGesture(TapGesture().onEnded { dismissKeyboard() })
    }

    // MARK: - Permissions

    private var canManage: Bool {
        Access.isManagerOrAdmin(session: session)
    }

    private var isAdmin: Bool {
        Access.isAdmin(session: session)
    }

    private var currentUser: User? {
        guard let id = session.currentUserId else { return nil }
        return users.first(where: { $0.id == id })
    }

    // MARK: - UI

    private var topBar: some View {
        HStack(spacing: 10) {
            Text("Каталог")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.app(.textPrimary))

            Spacer()

            if canManage {
                Button {
                    editingProduct = nil
                    createNewProduct = true
                    showProductEditor = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Товар")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color.app(.textPrimary))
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
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            SearchBar(text: $searchText, placeholder: "Поиск по названию...")

            FiltersMenu(
                filters: $filters,
                sort: $sort,
                countries: countries,
                manufacturers: manufacturers,
                categories: categories,
                dimensions: dimensions
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 0)
    }

    // MARK: - Filter/sort

    private var filteredAndSortedProducts: [Product] {
        var result = products

        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let q = searchText.lowercased()
            result = result.filter { $0.name.lowercased().contains(q) }
        }

        if let min = filters.minPrice {
            result = result.filter { NSDecimalNumber(decimal: $0.price).doubleValue >= min }
        }
        if let max = filters.maxPrice {
            result = result.filter { NSDecimalNumber(decimal: $0.price).doubleValue <= max }
        }

        if let country = filters.country {
            result = result.filter { $0.countryOfOrigin?.id == country.id }
        }
        if let manufacturer = filters.manufacturer {
            result = result.filter { $0.manufacturer?.id == manufacturer.id }
        }
        if let category = filters.category {
            result = result.filter { $0.category?.id == category.id }
        }
        if let dim = filters.dimensionPreset {
            result = result.filter { $0.dimensionPreset?.id == dim.id }
        }
        if filters.onlyAbove1000 {
            result = result.filter { NSDecimalNumber(decimal: $0.price).doubleValue > 1000.0 }
        }

        switch sort {
        case .default: break
        case .priceAsc:  result.sort { $0.price < $1.price }
        case .priceDesc: result.sort { $0.price > $1.price }
        case .nameAsc:   result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .nameDesc:  result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedDescending }
        }

        return result
    }

    // MARK: - Cart (строго текущий юзер)

    private func addToCart(_ product: Product) {
        do {
            guard let user = currentUser else { return }

            let cart = try ensureCart(for: user)

            if let existing = cart.items.first(where: { $0.product?.id == product.id }) {
                existing.quantity += 1
            } else {
                let item = CartItem(cart: cart, product: product, quantity: 1)
                context.insert(item)
                cart.items.append(item)
            }

            cart.updatedAt = Date()
            try context.save()
        } catch {
            print("AddToCart error:", error)
        }
    }

    private func setQuantity(for product: Product, to newQty: Int) {
        do {
            guard let user = currentUser else { return }

            let cart = try ensureCart(for: user)

            if let existing = cart.items.first(where: { $0.product?.id == product.id }) {
                if newQty <= 0 {
                    // remove item from cart
                    if let index = cart.items.firstIndex(of: existing) {
                        cart.items.remove(at: index)
                    }
                    context.delete(existing)
                } else {
                    existing.quantity = newQty
                }
            } else {
                if newQty > 0 {
                    let item = CartItem(cart: cart, product: product, quantity: newQty)
                    context.insert(item)
                    cart.items.append(item)
                }
            }

            cart.updatedAt = Date()
            try context.save()
        } catch {
            print("setQuantity error:", error)
        }
    }

    private func ensureCart(for user: User) throws -> Cart {
        if let c = user.cart { return c }

        if let existing = carts.first(where: { $0.owner?.id == user.id }) {
            user.cart = existing
            return existing
        }

        let cart = Cart(owner: user)
        context.insert(cart)
        user.cart = cart
        return cart
    }

    #if os(iOS)
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    #endif
}


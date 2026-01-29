//
//  DatabaseWorker.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import SwiftData

@MainActor
final class DatabaseWorker {
    private let context: ModelContext
    private let didSeedKey = "did_seed_v1"

    init(context: ModelContext) {
        self.context = context
    }

    func initFromJSONIfNeeded() throws {
        if UserDefaults.standard.bool(forKey: didSeedKey) { return }

        let seed = try loadSeed()
        try insertSeed(seed)

        try context.save()
        UserDefaults.standard.set(true, forKey: didSeedKey)
    }

    // MARK: - Load

    private func loadSeed() throws -> SeedDataDTO {
        guard let url = Bundle.main.url(forResource: "SeedData", withExtension: "json") else {
            throw NSError(domain: "Seed", code: 1, userInfo: [NSLocalizedDescriptionKey: "SeedData.json не найден в Bundle"])
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(SeedDataDTO.self, from: data)
    }

    // MARK: - Insert

    private func insertSeed(_ seed: SeedDataDTO) throws {
        var roleByCode: [String: RoleEntity] = [:]
        for r in seed.roles {
            let role = RoleEntity(code: r.code, title: r.title, rank: r.rank)
            context.insert(role)
            roleByCode[r.code] = role
        }

        var countryByCode: [String: Country] = [:]
        for c in seed.countries {
            let country = Country(code: c.code, name: c.name)
            context.insert(country)
            countryByCode[c.code] = country
        }

        var manufacturerByName: [String: Manufacturer] = [:]
        for m in seed.manufacturers {
            let country = m.countryCode.flatMap { countryByCode[$0] }
            let manufacturer = Manufacturer(name: m.name, website: m.website, country: country)
            context.insert(manufacturer)
            manufacturerByName[m.name] = manufacturer
        }

        var dimensionByCode: [String: DimensionPreset] = [:]
        for d in seed.dimensionPresets {
            let dim = DimensionPreset(
                code: d.code,
                title: d.title,
                lengthCm: d.lengthCm,
                widthCm: d.widthCm,
                heightCm: d.heightCm,
                weightKg: d.weightKg
            )
            context.insert(dim)
            dimensionByCode[d.code] = dim
        }

        var categoryByName: [String: ProductCategory] = [:]
        for c in seed.categories {
            let cat = ProductCategory(name: c.name, parent: nil)
            context.insert(cat)
            categoryByName[c.name] = cat
        }
        for c in seed.categories {
            guard let parentName = c.parentName,
                  let cat = categoryByName[c.name],
                  let parent = categoryByName[parentName] else { continue }
            cat.parent = parent
        }

        var statusByCode: [String: OrderStatus] = [:]
        for s in seed.orderStatuses {
            let st = OrderStatus(code: s.code, title: s.title, rank: s.rank)
            context.insert(st)
            statusByCode[s.code] = st
        }

        var paymentByCode: [String: PaymentMethod] = [:]
        for p in seed.paymentMethods {
            let pm = PaymentMethod(code: p.code, title: p.title)
            context.insert(pm)
            paymentByCode[p.code] = pm
        }

        var productBySku: [String: Product] = [:]
        for p in seed.products {
            let manufacturer = p.manufacturerName.flatMap { manufacturerByName[$0] }
            let country = p.countryCode.flatMap { countryByCode[$0] }
            let dimension = p.dimensionCode.flatMap { dimensionByCode[$0] }
            let category = p.categoryName.flatMap { categoryByName[$0] }

            let product = Product(
                sku: p.sku,
                name: p.name,
                productDescription: p.description,
                price: Decimal(p.price),
                oldPrice: p.oldPrice.map { Decimal($0) },
                discountPercent: p.discountPercent,
                imagePath: nil,
                imageURL: p.imageURL,
                isActive: p.isActive,
                manufacturer: manufacturer,
                countryOfOrigin: country,
                dimensionPreset: dimension,
                category: category
            )
            context.insert(product)
            productBySku[p.sku] = product
        }

        var userByEmail: [String: User] = [:]
        for u in seed.users {
            let email = u.email.lowercased()
            let phone = u.phone
            let role = roleByCode[u.roleCode]

            let salt = PasswordHasher.makeSalt()
            let hashed = PasswordHasher.hash(password: u.password, salt: salt)
            let stored = "\(salt):\(hashed)"

            let user = User(email: email, phone: phone, name: u.name, passwordHash: stored, role: role)
            context.insert(user)

            let cart = Cart(owner: user)
            context.insert(cart)
            user.cart = cart

            userByEmail[email] = user
        }

        for ci in seed.cartItems {
            guard let user = userByEmail[ci.userEmail.lowercased()],
                  let cart = user.cart,
                  let product = productBySku[ci.productSku] else { continue }

            let item = CartItem(cart: cart, product: product, quantity: ci.quantity)
            context.insert(item)
            cart.items.append(item)
        }

        for o in seed.orders {
            guard let user = userByEmail[o.userEmail.lowercased()],
                  let status = statusByCode[o.statusCode] else { continue }

            let payment = o.paymentMethodCode.flatMap { paymentByCode[$0] }
            let order = Order(user: user, status: status, comment: o.comment)
            order.paymentMethod = payment
            context.insert(order)

            for it in o.items {
                guard let product = productBySku[it.productSku] else { continue }
                let unit = it.unitPrice.map { NSDecimalNumber(value: $0).decimalValue } ?? product.price
                let orderItem = OrderItem(order: order, product: product, quantity: it.quantity, unitPrice: unit)
                context.insert(orderItem)
                order.items.append(orderItem)
            }
        }
    }
}

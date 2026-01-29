import SwiftUI
import SwiftData

struct ProductEditorView: View {
    let product: Product?
    let isNew: Bool
    let canDelete: Bool

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: [SortDescriptor(\Manufacturer.name)]) private var manufacturers: [Manufacturer]
    @Query(sort: [SortDescriptor(\Country.name)]) private var countries: [Country]
    @Query(sort: [SortDescriptor(\ProductCategory.name)]) private var categories: [ProductCategory]
    @Query(sort: [SortDescriptor(\DimensionPreset.title)]) private var dimensions: [DimensionPreset]

    @State private var sku: String = ""
    @State private var name: String = ""
    @State private var desc: String = ""
    @State private var price: String = ""
    @State private var oldPrice: String = ""
    @State private var discount: String = ""
    @State private var imageURL: String = ""
    @State private var isActive: Bool = true
    @State private var selectedManufacturer: Manufacturer?
    @State private var selectedCountry: Country?
    @State private var selectedCategory: ProductCategory?
    @State private var selectedDimension: DimensionPreset?
    @State private var errorText: String?
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Основное") {
                    TextField("SKU", text: $sku)
                    TextField("Название", text: $name)
                    TextField("Описание", text: $desc, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Цена") {
                    TextField("Цена", text: $price)
                        .keyboardType(.numberPad)

                    TextField("Старая цена", text: $oldPrice)
                        .keyboardType(.numberPad)

                    TextField("Скидка %", text: $discount)
                        .keyboardType(.numberPad)

                    if let computed = computedDiscountPriceText {
                        Text(computed)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Изображение") {
                    TextField("imageURL (для AsyncImage)", text: $imageURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }

                Section("Справочники") {
                    if manufacturers.isEmpty {
                        Text("Нет производителей. Добавь хотя бы одного в Seed/справочники.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Производитель", selection: $selectedManufacturer) {
                            Text("—").tag(Optional<Manufacturer>.none)
                            ForEach(manufacturers) { m in
                                Text(m.name).tag(Optional(m))
                            }
                        }
                    }

                    if countries.isEmpty {
                        Text("Нет стран. Добавь хотя бы одну.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Страна", selection: $selectedCountry) {
                            Text("—").tag(Optional<Country>.none)
                            ForEach(countries) { c in
                                Text("\(c.name) (\(c.code))").tag(Optional(c))
                            }
                        }
                    }

                    if categories.isEmpty {
                        Text("Нет категорий. Добавь хотя бы одну.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Категория", selection: $selectedCategory) {
                            Text("—").tag(Optional<ProductCategory>.none)
                            ForEach(categories) { c in
                                Text(c.name).tag(Optional(c))
                            }
                        }
                    }

                    if dimensions.isEmpty {
                        Text("Нет пресетов габаритов. Добавь хотя бы один.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Габариты", selection: $selectedDimension) {
                            Text("—").tag(Optional<DimensionPreset>.none)
                            ForEach(dimensions) { d in
                                Text(d.title).tag(Optional(d))
                            }
                        }
                    }
                }

                Section {
                    Toggle("Активен", isOn: $isActive)
                }

                if canDelete, product != nil {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Text("Удалить товар")
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "Новый товар" : "Редактирование")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear { load() }
            .alert("Ошибка", isPresented: Binding(get: { errorText != nil }, set: { _ in errorText = nil })) {
                Button("Ок", role: .cancel) {}
            } message: {
                Text(errorText ?? "")
            }
            .confirmationDialog(
                "Удалить товар?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Удалить", role: .destructive) { deleteProduct() }
                Button("Отмена", role: .cancel) {}
            }
        }
    }

    // MARK: - Computed

    private var computedDiscountPriceText: String? {
        guard
            let old = Int(oldPrice),
            let percent = Int(discount),
            old > 0,
            percent > 0, percent < 100
        else { return nil }

        let new = Double(old) * (1.0 - Double(percent) / 100.0)
        return "Цена со скидкой: \(Int(new)) ₽"
    }

    // MARK: - Load

    private func load() {
        guard let p = product else {
            isActive = true
            if selectedManufacturer == nil { selectedManufacturer = manufacturers.first }
            if selectedCountry == nil { selectedCountry = countries.first }
            if selectedCategory == nil { selectedCategory = categories.first }
            if selectedDimension == nil { selectedDimension = dimensions.first }
            return
        }

        sku = p.sku
        name = p.name
        desc = p.productDescription ?? ""

        price = String(NSDecimalNumber(decimal: p.price).intValue)
        oldPrice = p.oldPrice.map { String(NSDecimalNumber(decimal: $0).intValue) } ?? ""
        discount = p.discountPercent.map(String.init) ?? ""

        imageURL = p.imageURL ?? ""
        isActive = p.isActive

        selectedManufacturer = p.manufacturer
        selectedCountry = p.countryOfOrigin
        selectedCategory = p.category
        selectedDimension = p.dimensionPreset
    }

    // MARK: - Save

    private func save() {
        let skuTrim = sku.trimmingCharacters(in: .whitespacesAndNewlines)
        let nameTrim = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !skuTrim.isEmpty else { errorText = "SKU не должен быть пустым."; return }
        guard !nameTrim.isEmpty else { errorText = "Название не должно быть пустым."; return }

        guard let priceInt = Int(price), priceInt >= 0 else {
            errorText = "Цена должна быть числом (>= 0)."
            return
        }

   
        guard selectedManufacturer != nil else { errorText = "Выберите производителя."; return }
        guard selectedCountry != nil else { errorText = "Выберите страну."; return }
        guard selectedCategory != nil else { errorText = "Выберите категорию."; return }
        guard selectedDimension != nil else { errorText = "Выберите габариты."; return }

        let newPrice = Decimal(priceInt)
        let oldPriceInt: Int? = Int(oldPrice)
        let newOldPrice: Decimal? = oldPriceInt.map { Decimal($0) }
        let newDiscount: Int? = Int(discount)

        do {
            if let p = product {
                p.sku = skuTrim
                p.name = nameTrim
                p.productDescription = desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : desc

                p.price = newPrice
                p.oldPrice = newOldPrice
                p.discountPercent = newDiscount

                p.imageURL = imageURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : imageURL
                p.isActive = isActive

                p.manufacturer = selectedManufacturer
                p.countryOfOrigin = selectedCountry
                p.category = selectedCategory
                p.dimensionPreset = selectedDimension

                p.updatedAt = Date()
            } else {
                let p = Product(
                    sku: skuTrim,
                    name: nameTrim,
                    productDescription: desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : desc,
                    price: newPrice,
                    oldPrice: newOldPrice,
                    discountPercent: newDiscount,
                    imagePath: nil,
                    imageURL: imageURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : imageURL,
                    isActive: isActive,
                    manufacturer: selectedManufacturer,
                    countryOfOrigin: selectedCountry,
                    dimensionPreset: selectedDimension,
                    category: selectedCategory
                )
                context.insert(p)
            }

            try context.save()
            dismiss()
        } catch {
            errorText = "Не удалось сохранить: \(error.localizedDescription)"
        }
    }

    // MARK: - Delete (Admin only)

    private func deleteProduct() {
        guard let product else { return }

        do {
            let pid = product.id
            let predicate = #Predicate<OrderItem> { $0.product?.id == pid }
            var desc = FetchDescriptor(predicate: predicate)
            desc.fetchLimit = 1

            let hasRefs = try context.fetch(desc).first != nil
            if hasRefs {
                errorText = "Невозможно удалить товар, так как он присутствует в одном или нескольких заказах."
                return
            }

            context.delete(product)
            try context.save()
            dismiss()
        } catch {
            errorText = "Не удалось удалить: \(error.localizedDescription)"
        }
    }
}

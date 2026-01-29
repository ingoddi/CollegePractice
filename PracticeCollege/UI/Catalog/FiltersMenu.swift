//
//  FiltersMenu.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import SwiftUI

struct FiltersMenu: View {
    @Binding var filters: ProductFilters
    @Binding var sort: ProductSort

    let countries: [Country]
    let manufacturers: [Manufacturer]
    let categories: [ProductCategory]
    let dimensions: [DimensionPreset]

    @State private var minPriceText: String = ""
    @State private var maxPriceText: String = ""

    var body: some View {
        Menu {
            Section("Сортировка") {
                Picker("Сортировка", selection: $sort) {
                    ForEach(ProductSort.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
            }

            Section("Цена") {
                TextField("Мин", text: $minPriceText)
                    .keyboardType(.numberPad)
                    .onChange(of: minPriceText) { _, newValue in
                        filters.minPrice = Double(newValue)
                    }

                TextField("Макс", text: $maxPriceText)
                    .keyboardType(.numberPad)
                    .onChange(of: maxPriceText) { _, newValue in
                        filters.maxPrice = Double(newValue)
                    }

                Toggle("Только 1000+", isOn: $filters.onlyAbove1000)
            }

            Section("Страна") {
                Picker("Страна", selection: Binding(
                    get: { filters.country?.id },
                    set: { newId in
                        filters.country = countries.first(where: { $0.id == newId })
                    }
                )) {
                    Text("Любая").tag(Optional<UUID>.none)
                    ForEach(countries) { c in
                        Text("\(c.name) (\(c.code))").tag(Optional(c.id))
                    }
                }
            }

            Section("Производитель") {
                Picker("Производитель", selection: Binding(
                    get: { filters.manufacturer?.id },
                    set: { newId in
                        filters.manufacturer = manufacturers.first(where: { $0.id == newId })
                    }
                )) {
                    Text("Любой").tag(Optional<UUID>.none)
                    ForEach(manufacturers) { m in
                        Text(m.name).tag(Optional(m.id))
                    }
                }
            }

            Section("Категория") {
                Picker("Категория", selection: Binding(
                    get: { filters.category?.id },
                    set: { newId in
                        filters.category = categories.first(where: { $0.id == newId })
                    }
                )) {
                    Text("Любая").tag(Optional<UUID>.none)
                    ForEach(categories) { c in
                        Text(c.name).tag(Optional(c.id))
                    }
                }
            }

            Section("Габариты") {
                Picker("Габариты", selection: Binding(
                    get: { filters.dimensionPreset?.id },
                    set: { newId in
                        filters.dimensionPreset = dimensions.first(where: { $0.id == newId })
                    }
                )) {
                    Text("Любые").tag(Optional<UUID>.none)
                    ForEach(dimensions) { d in
                        Text(d.title).tag(Optional(d.id))
                    }
                }
            }

            Divider()

            Button("Сбросить фильтры") {
                filters.reset()
                minPriceText = ""
                maxPriceText = ""
                sort = .default
            }
        } label: {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.app(.textPrimary))
                .frame(width: 44, height: 44)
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
        .onAppear {
            // синхронизируем текстовые поля при открытии
            if let min = filters.minPrice { minPriceText = String(Int(min)) }
            if let max = filters.maxPrice { maxPriceText = String(Int(max)) }
        }
    }
}

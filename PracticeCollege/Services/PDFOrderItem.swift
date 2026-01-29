//
//  PDFOrderItem.swift
//  PracticeCollege
//
//  Created by Иван Карплюк on 28.01.2026.
//


import Foundation
import UIKit

struct PDFOrderItem {
    let name: String
    let quantity: Int
    let unitPrice: Decimal
}

enum PDFGenerator {
    static func generateOrderPDF(items: [PDFOrderItem], total: Decimal) throws -> URL {
        let date = Date()
        let dateString = fileDateFormatter.string(from: date)
        let totalString = formatMoney(total)
        let fileName = "Заказ \(totalString) \(dateString).pdf"
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "₽", with: "RUB")

        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4-ish @72dpi
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { ctx in
            ctx.beginPage()

            var y: CGFloat = 32
            let left: CGFloat = 28
            let right: CGFloat = pageRect.width - 28

            func draw(_ text: String, font: UIFont, color: UIColor = .black) {
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color
                ]
                let rect = CGRect(x: left, y: y, width: right - left, height: 1000)
                let h = text.boundingRect(with: CGSize(width: rect.width, height: .greatestFiniteMagnitude),
                                         options: [.usesLineFragmentOrigin, .usesFontLeading],
                                         attributes: attrs,
                                         context: nil).height
                text.draw(in: CGRect(x: left, y: y, width: rect.width, height: h), withAttributes: attrs)
                y += h + 10
            }

            draw("Заказ", font: .boldSystemFont(ofSize: 22))
            draw("Дата: \(uiDateFormatter.string(from: date))", font: .systemFont(ofSize: 12))
            draw("Итого: \(formatMoney(total))", font: .boldSystemFont(ofSize: 14))

            y += 8

            draw("Позиции:", font: .boldSystemFont(ofSize: 14))
            y += 4

            for (idx, item) in items.enumerated() {
                let lineTotal = item.unitPrice * Decimal(item.quantity)
                let line = "\(idx + 1). \(item.name)\n   \(formatMoney(item.unitPrice)) × \(item.quantity) = \(formatMoney(lineTotal))"
                draw(line, font: .systemFont(ofSize: 12))
                y += 2

                if y > pageRect.height - 80 {
                    ctx.beginPage()
                    y = 32
                }
            }

            y += 10
            draw("Спасибо за заказ!", font: .systemFont(ofSize: 12))
        }

        try data.write(to: url, options: .atomic)
        return url
    }

    private static func formatMoney(_ value: Decimal) -> String {
        let dbl = NSDecimalNumber(decimal: value).doubleValue
        return String(format: "%.0f ₽", dbl)
    }

    private static let fileDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd_HH-mm"
        return df
    }()

    private static let uiDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "dd.MM.yyyy HH:mm"
        return df
    }()
}

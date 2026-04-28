import Foundation

extension Decimal {
    func lrCurrencyString(code: String = "USD", fractionDigits: Int = 2) -> String {
        let ns = self as NSDecimalNumber
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = fractionDigits
        formatter.minimumFractionDigits = fractionDigits
        return formatter.string(from: ns) ?? "\(self)"
    }

    func lrPlainString(fractionDigits: Int = 2) -> String {
        let ns = self as NSDecimalNumber
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = fractionDigits
        formatter.minimumFractionDigits = fractionDigits
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        return formatter.string(from: ns) ?? "\(self)"
    }
}

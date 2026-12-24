import Foundation

/// License settings for PhotoForge Setup.
///
/// The installer stores only the SHA-256 fingerprint of each license code.
/// To make a new code, run:  python scripts/make_code.py --product bundle
/// (or lightcraft / photocraft) and paste the new fingerprint below. The code
/// itself is never in this repo.
enum LicenseConfig {
    static let bundleHash = "6ebec46a440ca38fc4f93a256858f01228ef69e787a62f584725c8a450514165"
    static let lightCraftHash = "e625f20cfcba1a81d7864381c6072891ea4d4b587857d7f5f89f164e98d8acc0"
    static let photoCraftHash = "241890c480b2525275cbf07b1d4c72db3098a76ebaf5bd59e80d7911ad56934c"

    static let products: [(product: ProductID, hash: String)] = [
        (.bundle, bundleHash),
        (.lightcraft, lightCraftHash),
        (.photocraft, photoCraftHash)
    ]

    static func hash(for product: ProductID) -> String {
        switch product {
        case .bundle: return bundleHash
        case .lightcraft: return lightCraftHash
        case .photocraft: return photoCraftHash
        }
    }

    /// Returns the product a license code unlocks, or nil if the code is not valid.
    static func product(for code: String) -> ProductID? {
        let fingerprint = InstallerModel.fingerprint(code)
        return products.first { $0.hash == fingerprint }?.product
    }
}

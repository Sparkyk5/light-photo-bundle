import Foundation

/// License settings for Light+Photo Bundle Setup.
///
/// The installer stores only the SHA-256 fingerprint of the license code.
/// To change the code, run:  python scripts/make_code.py "YOUR-CODE"
/// and paste the new fingerprint below. The code itself is never in this repo.
enum LicenseConfig {
    static let codeHash = "6ebec46a440ca38fc4f93a256858f01228ef69e787a62f584725c8a450514165"
}

// Standalone configuration checks. Never invoke Security or load a credential.
import Foundation

@main
struct KeychainGroupTests {
    static func main() {
        let suffix = "com.zachchase.GitTracker.SharedKeychain"
        let group = "A1B2C3D4E5." + suffix
        precondition(KeychainHelper.configuredGroup(group) == group)

        let invalid: [String?] = [
            nil, "", suffix, "." + suffix, "$(AppIdentifierPrefix)" + suffix,
            "A1B2C3D4E." + suffix, "A1B2C3D4E5X." + suffix,
            "A1B2C3D4E!." + suffix, "A1B2C3D4E5.other." + suffix,
            group + ".other", group + " ", "A1B2C3D4E5.com.example.other"
        ]
        for candidate in invalid {
            precondition(KeychainHelper.configuredGroup(candidate) == nil)
        }
        print("Passed shared group validation and rejection of \(invalid.count) invalid configurations")
    }
}

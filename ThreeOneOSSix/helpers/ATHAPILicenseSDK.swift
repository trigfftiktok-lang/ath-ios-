import Foundation
import CryptoKit
import Security

public struct ATHLicenseResult: Decodable {
    public let ok: Bool
    public let error: String?
    public let status: String?
    public let expires: String?
    public let request_nonce: String?
    public let server_timestamp: Int?
    public let response_signature: String?
    public let package: String?
    public let key: String?
    public let device_id: String?
}

public final class ATHAPILicenseSDK {
    private let baseURL = "https://athcheat.shop"
    private let packageToken = "424b741fb7d95ce7656583efe566c51e7e46674086c3112b6a6cbe936dfa6398"
    private let hmacSecret = "1b673bbd91d26a9a12773312ade6c348a96902ffc60a95693333a323e5716275"
    private let endpoint = "/api/sdk/verify"
    private let clockSkew: TimeInterval = 300
    public init() {}

    @discardableResult
    public func verify(licenseKey: String, completion: @escaping (Result<ATHLicenseResult, Error>) -> Void) -> URLSessionDataTask? {
        let deviceID = keychainDeviceID()
        let legacySignature = hmacHex(hmacSecret, "\(licenseKey)|\(deviceID)")
        let body: [String: Any] = ["token": packageToken, "key": licenseKey, "device_id": deviceID, "signature": legacySignature, "device_name": "iOS Device", "os_info": ProcessInfo.processInfo.operatingSystemVersionString, "dylibs": 0]
        guard let bodyData = try? JSONSerialization.data(withJSONObject: body, options: [.sortedKeys, .withoutEscapingSlashes]), let url = URL(string: baseURL + endpoint) else {
            completion(.failure(ATHError.invalidRequest))
            return nil
        }
        let timestamp = String(Int(Date().timeIntervalSince1970))
        let nonce = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let bodyHash = SHA256.hash(data: bodyData).map { String(format: "%02x", $0) }.joined()
        let canonical = ["ATH-REQUEST-SIGNATURE-V2", "POST", endpoint, timestamp, nonce, bodyHash, packageToken, licenseKey, deviceID].joined(separator: "\n")
        let key = SymmetricKey(data: Data(hmacSecret.utf8))
        let signature = HMAC<SHA256>.authenticationCode(for: Data(canonical.utf8), using: key).map { String(format: "%02x", $0) }.joined()
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.httpBody = bodyData
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2", forHTTPHeaderField: "X-ATH-Signature-Version")
        request.setValue(timestamp, forHTTPHeaderField: "X-ATH-Timestamp")
        request.setValue(nonce, forHTTPHeaderField: "X-ATH-Nonce")
        request.setValue(bodyHash, forHTTPHeaderField: "X-ATH-Body-SHA256")
        request.setValue(signature, forHTTPHeaderField: "X-ATH-Signature")
        let task = URLSession.shared.dataTask(with: request) { data, _, transportError in
            if let transportError { return completion(.failure(ATHError.network(transportError.localizedDescription))) }
            guard let data, let result = try? JSONDecoder().decode(ATHLicenseResult.self, from: data) else {
                return completion(.failure(ATHError.untrustedResponse))
            }
            if let code = result.error, !result.ok { return completion(.failure(ATHError.from(serverCode: code))) }
            guard result.ok, result.request_nonce == nonce, let serverTime = result.server_timestamp, abs(Date().timeIntervalSince1970 - Double(serverTime)) <= self.clockSkew, let status = result.status, let expires = result.expires, let deviceHash = result.device_id, let responseSignature = result.response_signature else { return completion(.failure(ATHError.untrustedResponse)) }
            let responseCanonical = ["ATH-RESPONSE-SIGNATURE-V2", nonce, String(serverTime), status, result.package ?? "", result.key ?? "", expires, deviceHash].joined(separator: "\n")
            guard self.hmacHex(self.hmacSecret, responseCanonical) == responseSignature else { return completion(.failure(ATHError.untrustedResponse)) }
            completion(.success(result))
        }
        task.resume()
        return task
    }

    private func hmacHex(_ secret: String, _ message: String) -> String {
        let key = SymmetricKey(data: Data(secret.utf8))
        return HMAC<SHA256>.authenticationCode(for: Data(message.utf8), using: key).map { String(format: "%02x", $0) }.joined()
    }

    private func keychainDeviceID() -> String {
        let service = "com.athcheat.device"; let account = "primary"
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        if SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data, let value = String(data: data, encoding: .utf8) { return value }
        let value = UUID().uuidString
        SecItemAdd([kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account, kSecValueData as String: Data(value.utf8)] as CFDictionary, nil)
        return value
    }
}

public enum ATHError: LocalizedError {
    case invalidRequest, untrustedResponse, keyExpired, keyDeleted, keyNotFound, unavailable
    case network(String)

    static func from(serverCode: String) -> ATHError {
        switch serverCode {
        case "key_expired": return .keyExpired
        case "key_deleted", "key_revoked": return .keyDeleted
        case "key_not_found": return .keyNotFound
        default: return .unavailable
        }
    }

    public var errorDescription: String? {
        switch self {
        case .invalidRequest: return "Invalid verification request. Please try again."
        case .untrustedResponse: return "The server response could not be verified. Check the connection and try again."
        case .keyExpired: return "License expired — enter a valid access key."
        case .keyDeleted: return "This license key was deleted. Contact the key provider."
        case .keyNotFound: return "License key not found. Check the key and try again."
        case .unavailable: return "License verification is temporarily unavailable. Try again later."
        case .network(let detail): return "Network error: \(detail)"
        }
    }
}

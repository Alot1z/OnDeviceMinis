import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

/// What the on-device model can do right now.
enum ModelAvailability: Equatable {
    case available
    case unavailable(String)

    var message: String {
        switch self {
        case .available:
            return "On-device model is ready."
        case .unavailable(let reason):
            return "Model not available on this device: \(reason)."
        }
    }
}

enum FoundationModelError: LocalizedError {
    case frameworkMissing
    case unavailable(String)

    var errorDescription: String? {
        switch self {
        case .frameworkMissing:
            return "Model not available on this device: this build has no FoundationModels framework."
        case .unavailable(let reason):
            return "Model not available on this device: \(reason)."
        }
    }
}

/// Thin wrapper over Apple Foundation Models. No network call and no fallback
/// model: when the framework or the system model is missing, it says so.
@MainActor
final class FoundationModelService {
    var availability: ModelAvailability {
        #if canImport(FoundationModels)
        switch SystemLanguageModel.default.availability {
        case .available:
            return .available
        case .unavailable(.deviceNotEligible):
            return .unavailable("the device is not eligible")
        case .unavailable(.appleIntelligenceNotEnabled):
            return .unavailable("Apple Intelligence is off")
        case .unavailable(.modelNotReady):
            return .unavailable("the model is not ready yet")
        case .unavailable:
            return .unavailable("unknown reason")
        @unknown default:
            return .unavailable("unknown reason")
        }
        #else
        return .unavailable("this build has no FoundationModels framework")
        #endif
    }

    func reply(to prompt: String) async throws -> String {
        #if canImport(FoundationModels)
        let session = LanguageModelSession(
            instructions: "You are a helpful assistant on this iPhone. Answer in plain text."
        )
        let response = try await session.respond(to: prompt)
        return response.content
        #else
        throw FoundationModelError.frameworkMissing
        #endif
    }
}

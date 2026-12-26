import Combine
import Foundation

struct ChatMessage: Codable, Identifiable, Equatable {
    enum Role: String, Codable {
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    let text: String
    let date: Date

    init(id: UUID = UUID(), role: Role, text: String, date: Date = Date()) {
        self.id = id
        self.role = role
        self.text = text
        self.date = date
    }
}

/// One conversation, saved as JSON in Application Support.
@MainActor
final class ChatStore: ObservableObject {
    @Published private(set) var messages: [ChatMessage] = []
    @Published private(set) var isSending = false
    @Published private(set) var errorText: String?
    @Published private(set) var availability: ModelAvailability

    private let service = FoundationModelService()
    private let fileURL: URL

    init() {
        availability = service.availability
        fileURL = ChatStore.storageURL()
        load()
    }

    private static func storageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        let folder = base.appendingPathComponent("OnDeviceMinis", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("conversation.json")
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([ChatMessage].self, from: data) else {
            return
        }
        messages = saved
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(messages)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            errorText = "Could not save the conversation: \(error.localizedDescription)"
        }
    }

    func refreshAvailability() {
        availability = service.availability
    }

    func send(_ text: String) {
        let prompt = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, !isSending else { return }

        refreshAvailability()
        guard availability == .available else { return }

        errorText = nil
        messages.append(ChatMessage(role: .user, text: prompt))
        save()
        isSending = true

        Task { @MainActor in
            defer { isSending = false }
            do {
                let answer = try await service.reply(to: prompt)
                messages.append(ChatMessage(role: .assistant, text: answer))
                save()
            } catch {
                errorText = error.localizedDescription
            }
        }
    }

    func clear() {
        messages = []
        errorText = nil
        save()
    }
}

import SwiftUI

struct ChatView: View {
    @ObservedObject var store: ChatStore
    @State private var draft = ""

    private var canSend: Bool {
        store.availability == .available
            && !store.isSending
            && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            List(store.messages) { message in
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.role == .user ? "You" : "Minis")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(message.text)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .listStyle(.plain)
            if let error = store.errorText {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
            }
            inputBar
        }
        .onAppear {
            store.refreshAvailability()
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Minis")
                    .font(.headline)
                Text(store.availability == .available ? "On-device model" : store.availability.message)
                    .font(.caption)
                    .foregroundStyle(store.availability == .available ? Color.secondary : Color.orange)
            }
            Spacer()
            Button("Clear") {
                store.clear()
                draft = ""
            }
            .buttonStyle(.borderless)
            .disabled(store.messages.isEmpty || store.isSending)
        }
        .padding()
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            TextField("Message", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)
                .disabled(store.availability != .available || store.isSending)
            Button(store.isSending ? "..." : "Send") {
                let text = draft
                draft = ""
                store.send(text)
            }
            .disabled(!canSend)
        }
        .padding()
    }
}

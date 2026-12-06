import Foundation

struct Note: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String = ""
    var modified = Date()

    var title: String {
        let first = text
            .split(whereSeparator: \.isNewline)
            .first
            .map(String.init) ?? ""
        return first.isEmpty ? "New Note" : first
    }

    var preview: String {
        let lines = text.split(whereSeparator: \.isNewline)
        return lines.count > 1 ? String(lines[1]) : "No additional text"
    }
}

final class NoteStore: ObservableObject {
    @Published var notes: [Note] = [] {
        didSet { save() }
    }

    private let fileURL: URL = {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("notes.json")
    }()

    init() {
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Note].self, from: data)
        else { return }
        notes = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}

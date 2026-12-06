import SwiftUI

struct ContentView: View {
    @StateObject private var store = NoteStore()
    @State private var path: [UUID] = []
    @State private var search = ""

    private var visibleNotes: [Note] {
        let sorted = store.notes.sorted { $0.modified > $1.modified }
        guard !search.isEmpty else { return sorted }
        return sorted.filter { $0.text.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(visibleNotes) { note in
                    NavigationLink(value: note.id) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(note.title)
                                .font(.headline)
                                .lineLimit(1)
                            HStack(spacing: 8) {
                                Text(note.modified, style: .date)
                                Text(note.preview)
                                    .lineLimit(1)
                            }
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                .onDelete { offsets in
                    let ids = offsets.map { visibleNotes[$0].id }
                    store.notes.removeAll { ids.contains($0.id) }
                }
            }
            .overlay {
                if store.notes.isEmpty {
                    Text("No notes yet.\nTap + to create one.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Notes")
            .searchable(text: $search)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        let note = Note()
                        store.notes.append(note)
                        path.append(note.id)
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let index = store.notes.firstIndex(where: { $0.id == id }) {
                    EditorView(note: $store.notes[index])
                } else {
                    Text("Note not found")
                }
            }
            .onChange(of: path) { _ in
                // Remove blank notes once you leave them
                store.notes.removeAll { $0.text.isEmpty && !path.contains($0.id) }
            }
        }
    }
}

struct EditorView: View {
    @Binding var note: Note
    @FocusState private var focused: Bool

    var body: some View {
        TextEditor(text: $note.text)
            .focused($focused)
            .padding(.horizontal, 12)
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: note.text) { _ in
                note.modified = Date()
            }
            .onAppear {
                if note.text.isEmpty { focused = true }
            }
    }
}

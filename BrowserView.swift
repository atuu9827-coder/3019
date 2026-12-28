import SwiftUI
import UniformTypeIdentifiers

struct BrowserView: View {
    @State private var currentURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    @State private var entries: [URL] = []
    @State private var searchText = ""
    @State private var showImporter = false
    @State private var showNewFolder = false
    @State private var folderName = ""
    @State private var selectedFile: URL?
    @State private var alertMessage: String?

    private var visibleEntries: [URL] {
        let sorted = entries.sorted {
            let a = (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            let b = (try? $1.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            return a == b ? $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending : a
        }
        return searchText.isEmpty ? sorted : sorted.filter { $0.lastPathComponent.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "folder.fill").foregroundColor(.cyan)
                    Text(currentURL.lastPathComponent.isEmpty ? "3015" : currentURL.lastPathComponent)
                        .font(.headline).lineLimit(1)
                    Spacer()
                    Button { showNewFolder = true } label: { Image(systemName: "folder.badge.plus") }
                    Button { showImporter = true } label: { Image(systemName: "square.and.arrow.down") }
                }
                .padding()
                .background(Color.white.opacity(0.04))

                List {
                    if currentURL.path != FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path {
                        Button { currentURL.deleteLastPathComponent(); load() } label: {
                            Label("Back", systemImage: "arrow.turn.up.left")
                        }
                    }
                    ForEach(visibleEntries, id: \.self) { url in
                        let isDirectory = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                        HStack(spacing: 12) {
                            Image(systemName: isDirectory ? "folder.fill" : "doc.text")
                                .foregroundColor(isDirectory ? .cyan : .gray)
                                .frame(width: 25)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(url.lastPathComponent).lineLimit(1)
                                Text(isDirectory ? "Folder" : fileSize(url))
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Menu {
                                Button("Rename", systemImage: "pencil") { rename(url) }
                                Button("Share / Export", systemImage: "square.and.arrow.up") { selectedFile = url }
                                Button("Delete", systemImage: "trash", role: .destructive) { delete(url) }
                            } label: {
                                Image(systemName: "ellipsis").foregroundColor(.secondary).padding(8)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if isDirectory { currentURL = url; load() }
                            else { selectedFile = url }
                        }
                    }
                }
                .listStyle(.plain)
                .searchable(text: $searchText, prompt: "Search files")
            }
            .background(Color(red: 0.055, green: 0.065, blue: 0.085))
            .navigationTitle("3015")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { currentURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]; load() } label: {
                        Image(systemName: "house")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { load() } label: { Image(systemName: "arrow.clockwise") }
                }
            }
            .preferredColorScheme(.dark)
            .onAppear(perform: load)
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
                do {
                    for source in try result.get() {
                        let access = source.startAccessingSecurityScopedResource()
                        defer { if access { source.stopAccessingSecurityScopedResource() } }
                        let destination = currentURL.appendingPathComponent(source.lastPathComponent)
                        if FileManager.default.fileExists(atPath: destination.path) {
                            throw NSError(domain: "3015", code: 1, userInfo: [NSLocalizedDescriptionKey: "A file with that name already exists."])
                        }
                        try FileManager.default.copyItem(at: source, to: destination)
                    }
                    load()
                } catch { alertMessage = error.localizedDescription }
            }
            .sheet(item: Binding(get: { selectedFile.map(FileItem.init) }, set: { selectedFile = $0?.url })) { item in
                ShareSheet(items: [item.url])
                    .preferredColorScheme(.dark)
            }
            .alert("New Folder", isPresented: $showNewFolder) {
                TextField("Folder name", text: $folderName)
                Button("Create") { createFolder() }
                Button("Cancel", role: .cancel) { folderName = "" }
            }
            .alert("3015", isPresented: Binding(get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: { Text(alertMessage ?? "") }
        }
        .navigationViewStyle(.stack)
    }

    private func load() {
        do { entries = try FileManager.default.contentsOfDirectory(at: currentURL, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey], options: [.skipsHiddenFiles]) }
        catch { entries = []; alertMessage = error.localizedDescription }
    }

    private func createFolder() {
        let name = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        do {
            try FileManager.default.createDirectory(at: currentURL.appendingPathComponent(name), withIntermediateDirectories: false)
            folderName = ""; load()
        } catch { alertMessage = error.localizedDescription }
    }

    private func delete(_ url: URL) {
        do { try FileManager.default.removeItem(at: url); load() }
        catch { alertMessage = error.localizedDescription }
    }

    private func rename(_ url: URL) {
        let alert = UIAlertController(title: "Rename", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = url.lastPathComponent }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { _ in
            guard let name = alert.textFields?.first?.text, !name.isEmpty else { return }
            let target = url.deletingLastPathComponent().appendingPathComponent(name)
            do { try FileManager.default.moveItem(at: url, to: target); load() }
            catch { alertMessage = error.localizedDescription }
        })
        UIApplication.shared.topController?.present(alert, animated: true)
    }

    private func fileSize(_ url: URL) -> String {
        let bytes = ((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }
}

private struct FileItem: Identifiable {
    let id = UUID()
    let url: URL
    init(_ url: URL) { self.url = url }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

private extension UIApplication {
    var topController: UIViewController? {
        connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first { $0.isKeyWindow }?.rootViewController
    }
}

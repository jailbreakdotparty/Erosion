//
//  FileBrowserView.swift
//  AccessiblePlus
//
//  Created by lunginspector on 5/12/26.
//

import SwiftUI
import QuickLook
import Combine

// at userdefaults please do not kill me
extension UserDefaults {
    func setCodable<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        set(data, forKey: key)
    }

    func codable<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

enum FileSortMode: String, CaseIterable, Codable, Hashable {
    case system, name, date, type, size
    
    var id: String { label }
    
    var label: String {
        switch self {
        case .system: return "Default"
        case .name: return "Name"
        case .date: return "Date"
        case .type: return "Type"
        case .size: return "Size"
        }
    }
}

enum FileBrowserState {
    case loading, loaded, noPerms, noFiles, unknownError
    
    var description: String {
        switch self {
        case .noFiles: return "This directory is empty."
        case .noPerms: return "You don't have permission to view the files in this directory."
        case .unknownError: return "Unknown error."
        default: return ""
        }
    }
    
    var symbol: String {
        switch self {
        case .noFiles: return "questionmark.folder"
        case .noPerms: return "externaldrive.badge.xmark"
        case .unknownError: return "exclamationmark.triangle"
        default: return ""
        }
    }
}

struct FileBrowserView: View {
    @EnvironmentObject var mgr: ErosionManager
    
    var path: URL = URL(fileURLWithPath: "/")
    var isContainer = false
    var shouldGrant = false
    
    @State private var files = [FileItem]()
    private var unfilteredFiles: [FileItem] {
        var sorted: [FileItem]
        
        switch chosenSort {
        case .system:
            sorted = files
        case .name:
            sorted = files.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .date:
            sorted = files.sorted { $0.modifiedDate > $1.modifiedDate }
        case .type:
            sorted = files.sorted { $0.type.sortOrder < $1.type.sortOrder }
        case .size:
            sorted = files.sorted { $0.size < $1.size }
        }
        sorted = filesAscend ? sorted : sorted.reversed()
        sorted = sorted.sorted { a, b in
            a.hidden && !b.hidden
        }
        return sorted
    }
    
    @State private var searchText = ""
    private var dirFiles: [FileItem] {
        guard !searchText.isEmpty else { return unfilteredFiles }
        return unfilteredFiles.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    @State private var showFavs = false
    @State private var showSettingsSheet = false
    @State private var showFileImporter = false
    @AppStorage("fmInode") var fmInode = 7500000
    @AppStorage("chosenSort") var chosenSort: FileSortMode = .system
    @AppStorage("filesAscend") var filesAscend = true
    @AppStorage("listStyle") var listStyle = 1
    @AppStorage("hideDates") var hideDates = false
    @AppStorage("textViewerSize") var textViewerSize = 10
    @AppStorage("useMonospaced") var useMonospaced = true
    
    @State private var currentState = FileBrowserState.loading
    @State private var localizedError = ""
    @State private var isLoadingInBackground = false
    
    var body: some View {
        Group {
            if currentState == .loading {
                VStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(1.25)
                    Text("Loading Files...")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            } else if currentState == .loaded {
                List {
                    ForEach(dirFiles) { file in
                        if file.type == .folder {
                            FolderRow(file: file, shouldGrant: shouldGrant, isContainer: isContainer)
                        } else {
                            FileRow(file: file)
                        }
                    }
                }
            } else {
                VStack(spacing: 8) {
                    Image(systemName: currentState.symbol)
                        .font(.largeTitle)
                    if currentState == .noFiles {
                        Text(currentState.description)
                    } else {
                        VStack {
                            Text("Failed to load files from path!")
                            Text(currentState == .unknownError ? localizedError : currentState.description)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(path.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .adaptiveNavTitle(isLoadingInBackground, value1: "Reloading Files...", value2: "")
        .customListStyle(listStyle)
        .adaptiveListMargin()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ForEach(isContainer ? [FileSortMode.system, FileSortMode.name] : FileSortMode.allCases, id: \.self) { option in
                        Button {
                            chosenSort = option
                        } label: {
                            if chosenSort == option {
                                Label(option.label, systemImage: "checkmark")
                                    .tag(option)
                            } else {
                                Text(option.label)
                                    .tag(option)
                            }
                        }
                    }
                    Divider()
                    Button {
                        filesAscend.toggle()
                    } label: {
                        Label(filesAscend ? "Ascending" : "Descending", systemImage: filesAscend ? "chevron.up" : "chevron.down")
                    }
                } label: {
                    Label("Sort", systemImage: "line.3.horizontal.decrease")
                }
                .labelStyle(.iconOnly)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if !isContainer {
                        Menu {
                            Button {
                                Alertinator.shared.prompt(title: "What would you like to call your new file? Make sure you attach an extension at the end.", placeholder: "new.txt", completion: { name in
                                    let name = name ?? ""
                                    if !name.isEmpty {
                                        do {
                                            let fileURL = path.appendingPathComponent(name)
                                            try Data().write(to: fileURL)
                                            mgr.refreshFiles.toggle()
                                        } catch {
                                            print("(fm) failed to create file: \(error.localizedDescription)")
                                            Alertinator.shared.alert(title: "Failed to create file!", body: Errors.checkLogs)
                                        }
                                    }
                                })
                            } label: {
                                Label("File", systemImage: "doc")
                            }
                            
                            Button {
                                Alertinator.shared.prompt(title: "What would you like to call your new property list?", placeholder: "Plist Name", completion: { name in
                                    let name = name ?? ""
                                    if !name.isEmpty {
                                        do {
                                            let fileURL = path.appendingPathComponent(name + ".plist")
                                            let data = try PropertyListSerialization.data(fromPropertyList: NSMutableDictionary(), format: .xml, options: 0)
                                            try data.write(to: fileURL)
                                            mgr.refreshFiles.toggle()
                                        } catch {
                                            print("(fm) failed to create plist: \(error.localizedDescription)")
                                            Alertinator.shared.alert(title: "Failed to create property list!", body: Errors.checkLogs)
                                        }
                                    }
                                })
                            } label: {
                                Label("Property List", systemImage: "tablecells")
                            }
                            
                            Button {
                                Alertinator.shared.prompt(title: "What would you like to call your new folder?", placeholder: "Folder Name", completion: { name in
                                    let name = name ?? ""
                                    if !name.isEmpty {
                                        do {
                                            try fm.createDirectoryIfNeeded(at: path.appendingPathComponent(name))
                                            mgr.refreshFiles.toggle()
                                        } catch {
                                            print("(fm) failed to create folder: \(error.localizedDescription)")
                                            Alertinator.shared.alert(title: "Failed to create folder!", body: Errors.checkLogs)
                                        }
                                    }
                                })
                            } label: {
                                Label("Folder", systemImage: "folder")
                            }
                            
                            Button {
                                Alertinator.shared.prompt(title: "Where would you like your new symlink to point to?", placeholder: "/path/to/dir", completion: { symPath in
                                    let symPath = symPath ?? ""
                                    if !symPath.isEmpty {
                                        do {
                                            try fm.createSymbolicLink(atPath: path.appendingPathComponent(URL(fileURLWithPath: symPath).lastPathComponent).path, withDestinationPath: symPath)
                                            mgr.refreshFiles.toggle()
                                        } catch {
                                            print("(fm) failed to create symlink: \(error.localizedDescription)")
                                            Alertinator.shared.alert(title: "Failed to create symlink!", body: "\(error.localizedDescription)")
                                        }
                                    }
                                })
                            } label: {
                                Label("Symlink", systemImage: "arrow.up.right.circle")
                            }
                        } label: {
                            Label("New...", systemImage: "plus")
                        }
                        
                        Button {
                            showFileImporter.toggle()
                        } label: {
                            Label("Import File", systemImage: "arrow.down.doc")
                        }
                        Divider()
                    }
                    
                    Button {
                        showFavs.toggle()
                    } label: {
                        Label("Favorites", systemImage: "star")
                    }
                    
                    Button {
                        Alertinator.shared.prompt(title: "Where would you like to go?", text: path.path, completion: { path in
                            let path = generateNavPath(path: path ?? "")
                            
                            mgr.fmNavPath.append(FMNavObj(url: URL(fileURLWithPath: path), isContainer: false, shouldGrant: true))
                        })
                    } label: {
                        Label("Go to Directory...", systemImage: "arrow.right.arrow.left")
                    }
                    
                    Divider()
                    
                    Button {
                        showSettingsSheet = true
                    } label: {
                        Label("Settings", systemImage: "gear")
                    }
                } label: {
                    Label("Actions", systemImage: "ellipsis")
                }
                .labelStyle(.iconOnly)
            }
        }
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.item]) { result in
            handleImport(result)
        }
        .refreshable {
            mgr.refreshFiles.toggle()
        }
        .onAppear {
            if !mgr.storedUIFiles.isEmpty && mgr.storedNavURL == path {
                loadFilesFromPath()
                currentState = .loaded
            } else {
                if shouldGrant {
                    let res = wq.grantAccess(path: path.path)
                    loadFilesFromPath()
                    /*
                    if res.0 {
                        loadFilesFromPath()
                    } else {
                        currentState = .noPerms
                    }
                     */
                } else {
                    loadFilesFromPath()
                }
            }
        }
        .onChange(of: mgr.refreshFiles) {
            loadFilesFromPath(skipSaved: true)
        }
        .sheet(isPresented: $showSettingsSheet) {
            FMSettings()
        }
        .sheet(isPresented: $showFavs) {
            FavoritesSheet()
        }
    }
    
    // MARK: handle UI files
    private func loadFilesFromPath(skipSaved: Bool = false) {
        if isContainer {
            loadFilesForContainer(skipSaved: skipSaved)
        } else {
            loadFiles()
        }
    }
    
    private func loadFiles() {
        currentState = .loading
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                var unsortedFiles: [FileItem] = []
                let pathFiles = try fm.contentsOfDirectory(at: path, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey, .contentModificationDateKey])
                
                unsortedFiles = pathFiles.map { fileURL in
                    return getFileItem(at: fileURL)
                }
                files = unsortedFiles
                if dirFiles.isEmpty {
                    currentState = .noFiles
                } else {
                    currentState = .loaded
                }
            } catch {
                let nserror = error as NSError
                print("[!] failed to load files from \(path.path): \(nserror.localizedDescription) (code \(nserror.code))")
                if nserror.code == NSFileReadNoPermissionError {
                    currentState = .noPerms
                } else {
                    localizedError = nserror.localizedDescription
                    currentState = .unknownError
                }
            }
        }
    }
    
    // if files already exist in saved + nothing's been added to the storedUIFiles array: just load and break
    private func loadFilesForContainer(skipSaved: Bool = false) {
        currentState = .loading
        DispatchQueue.global(qos: .userInitiated).async {
            if !skipSaved {
                if !mgr.storedUIFiles.isEmpty && mgr.storedNavURL == path {
                    files = mgr.storedUIFiles
                    currentState = .loaded
                    return
                }
            }
            // load what's already been saved for container files (if it exists)
            if let saved = UserDefaults.standard.codable([FileItem].self, forKey: "savedFiles_\(path.path)") {
                files = saved
                currentState = .loaded
                isLoadingInBackground = true
            }
            // then fetch with pathleak
            var newFiles: [FileItem] = []
            let paths = fsHandlers.getDirPaths(path.path, maxInode: fmInode)
            for path in paths {
                newFiles.append(getFileItem(at: URL(fileURLWithPath: path)))
            }
            UserDefaults.standard.setCodable(newFiles, forKey: "savedFiles_\(path.path)")
            // if it's empty then write what's already been changed to the ui, else just update the files already showing up in the ui
            DispatchQueue.main.async {
                if dirFiles.isEmpty {
                    files = newFiles
                    mgr.storedUIFiles = newFiles
                } else {
                    var currentFiles = unfilteredFiles
                    // remove the files that no longer exist in the unsortedFiles array
                    let newFileURLs = newFiles.map { $0.fileURL }
                    currentFiles.removeAll { !newFileURLs.contains($0.fileURL) }
                    // add any files that do suddenly exist
                    let existingFileURLs = currentFiles.map { $0.fileURL }
                    let newFilesNotInUI = newFiles.filter( { !existingFileURLs.contains($0.fileURL) })
                    let joinedFiles = currentFiles + newFilesNotInUI
                    files = joinedFiles
                    mgr.storedUIFiles = joinedFiles
                }
                mgr.storedNavURL = path
                if dirFiles.isEmpty {
                    currentState = .noFiles
                } else {
                    currentState = .loaded
                }
                isLoadingInBackground = false
            }
        }
    }
    
    // MARK: handle import
    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let fileURL):
            do {
                let stopAccess = fileURL.startAccessingSecurityScopedResource()
                defer {
                    if stopAccess {
                        fileURL.stopAccessingSecurityScopedResource()
                    }
                }
                let data = try Data(contentsOf: fileURL)
                
                let newURL = path.appendingPathComponent(fileURL.lastPathComponent)
                try? fm.removeItem(at: newURL)
                
                try data.write(to: newURL)
                mgr.refreshFiles.toggle()
            } catch {
                print("(fm) failed to import file: \(error.localizedDescription)")
                Alertinator.shared.alert(title: "Failed to import file!", body: "\(error.localizedDescription)")
            }
        case .failure(let error):
            print("(fm) failed to import file: \(error.localizedDescription)")
            Alertinator.shared.alert(title: "Failed to import file!", body: "\(error.localizedDescription)")
        }
    }
}

// MARK: user interface
extension View {
    @ViewBuilder
    func customListStyle(_ selection: Int) -> some View {
        switch selection {
        case 2: self.listStyle(.inset)
        case 3: self.listStyle(.grouped)
        default: self.listStyle(.insetGrouped)
        }
    }
    
    @ViewBuilder
    func adaptiveListMargin() -> some View {
        if #available(iOS 19.0, *) {
            self.contentMargins(.top, 1)
        } else { self.contentMargins(.top, 1) }
    }
    
    @ViewBuilder
    func adaptiveNavTitle(_ bool: Bool, value1: String, value2: String) -> some View {
        if #available(iOS 19.0, *) {
            self.navigationSubtitle(bool ? value1 : value2)
        } else { self }
    }
}

struct KeyboardDismissObserver: ViewModifier {
    var action: () -> Void
    
    func body(content: Content) -> some View {
        content
            .onReceive(Publishers.keyboardDismissed) { _ in
                action()
            }
    }
}

extension Publishers {
    static var keyboardDismissed: AnyPublisher<Void, Never> {
        NotificationCenter.default
            .publisher(for: UIResponder.keyboardDidHideNotification)
            .map { _ in () }
            .eraseToAnyPublisher()
    }
}

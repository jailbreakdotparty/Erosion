//
//  ErosionManager.swift
//  Erosion
//
//  Created by lunginspector on 8/24/26.
//

import Combine
import SwiftUI

let build = "Release"

enum Errors {
    static var checkLogs = "Check error logs for more detailed information."
}

enum AppURL {
    static let pb = URL.documentsDirectory.appendingPathComponent("PosterBoard")
    static let pbFolders = AppURL.pb.appendingPathComponent("Wallpapers")
    static let ps = URL.documentsDirectory.appendingPathComponent("Passcode Themes")
}

enum AppMsg {
    static let opFailed = "Restart the app and try again. If this issue persists, your device may be unsupported, or this specific tweak may not work on your device properly."
    static let applied = "Respring your device for changes to take effect."
    static let unsupported = "We're sorry, but the exploits that Erosion rely on are patched in this version. Please exit the app."
}

enum FSPaths {
    static let appContainers = "/var/mobile/Containers/Data/Application"
    static let appBundles = "/var/containers/Bundle/Application"
    static let containersRoot = "/var/mobile/Containers"
    static let mediaRoot = "/var/mobile/Media"
    static let library = "/var/mobile/Library"
}

enum FSURL {
    static let appContainers = URL(fileURLWithPath: FSPaths.appContainers)
    static let sysGroup = URL(fileURLWithPath: "/var/containers/Shared/SystemGroup")
    static let configProfiles = FSURL.sysGroup.appendingPathComponent("systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles")
    static let internalDaemons = URL(fileURLWithPath: "/var/mobile/Containers/Data/InternalDaemon")
    static let appPlugins = URL(fileURLWithPath: "/var/mobile/Containers/Data/PluginKitPlugin")
    static let appGroup = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup")
    static let systemData = URL(fileURLWithPath: "/var/containers/Data/System")
}

struct FMNavObj: Identifiable, Hashable {
    var id: String { url.path }
    let url: URL
    let isContainer: Bool
    let shouldGrant: Bool
}

final class ErosionManager: ObservableObject {
    static let shared = ErosionManager()
    @Published var logOutput = ""
    @Published var shouldRespring = false
    @Published var refreshFiles = false
    
    @Published var fmNavPath = NavigationPath()
    @AppStorage("favList") var favorites: [FavoriteItem] = []
    
    @Published var storedUIFiles = [FileItem]()
    @Published var storedNavURL: URL = URL(fileURLWithPath: "/")
    
    @AppStorage("pbContainerHash") var pbContainerHash = ""
    @AppStorage("mpContainerHash") var mpContainerHash = ""
    private var leakedPaths = [String]()
    @Published var isFetching = false
    
    init() {}
    
    func isFavorited(_ item: FileItem) -> Bool {
        if let _ = favorites.firstIndex(where: { $0.path == item.fileURL.path }) {
            return true
        }
        return false
    }

    func addFavorite(_ item: FileItem, isContainer: Bool = false, shouldGrant: Bool = true) {
        favorites.append(FavoriteItem(label: item.name, path: item.fileURL.path, isContainer: isContainer, shouldGrant: shouldGrant))
    }

    func removeFavorite(_ item: FileItem) {
        if let index = favorites.firstIndex(where: { $0.path == item.fileURL.path }) {
            favorites.remove(at: index)
        }
    }
    
    func fetchContainerHashes(withInode maxInode: Int) -> Bool {
        var mpDidUpdate = false
        var pbDidUpdate = false
        leakedPaths = fsHandlers.getDirPaths(FSPaths.appContainers, maxInode: maxInode)
        if let mpNewHash = fsHandlers.getContainerPath(leakedPaths, forMatch: "com.apple.mobilephone", hashOnly: true) {
            mpContainerHash = mpNewHash
            mpDidUpdate = true
        }
        if let pbNewHash = fsHandlers.getContainerPath(leakedPaths, forMatch: "com.apple.PosterBoard", hashOnly: true) {
            pbContainerHash = pbNewHash
            pbDidUpdate = true
        }
        return mpDidUpdate && pbDidUpdate
    }
}

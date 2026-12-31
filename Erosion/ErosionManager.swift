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
    static let backups = FSURL.library.appendingPathComponent(".DONOTDELETE_ErosionBackups")
}

enum AppMsg {
    static let opFailed = "Restart the app and try again. If this issue persists, your device may be unsupported, or this specific tweak may not work on your device properly."
    static let applied = "Respring your device for changes to take effect."
    static let unsupported = "We're sorry, but the exploits that Erosion rely on are patched in this version. Please exit the app."
    static let idiot = "Erosion was unable to detect its App Group ID and will be using a default value. worse_query will likely fail and some tweaks will not work. If you are using LiveContainer or a paid/enterprise certificate, that is likely causing this issue. It is recommended to install Erosion using your own Apple ID and a reliable tool of choice. Please do not ask for support if things are not working."
    static let superIdiot = "Most, if not, all tweaks will not work properly. There is a good chance that you signed Erosion with a certificate that does not have the Siri entitlement. It is recommended to install Erosion using your own Apple ID and a reliable tool of choice. Please do not ask for support if things are not working."
    static let understandWillStayQuiet = "I understand and will not complain."
    
    static let confirmRevert = "Are you sure you'd like to revert this tweak?"
    static let applyHeader = "Applied tweak successfully!"
    static let revertHeader = "Reverted tweak successfully!"
    static let respring = "Respring your device for changes to take effect."
    static let reboot = "Reboot your device for changes to take effect."
    static let respringButMaybeReboot = "Respring your device for changes to take effect. If they do not, reboot your device."
    
    static let applyFailedHeader = "Failed to apply tweak!"
    static let applyFailed = "Restart the app and try again. If this issue persists, try rebooting your device or reinstalling Erosion."
    static let revertFailedHeader = "Failed to revert tweak!"
    
    static let tweakFailedInitHeader = "Failed to prepare tweak!"
    static let tweakFailedInit = "This tweak will not function properly. It is recommended that you restart the app."
    
    static let checkLogs = "Check logs for more detailed information."
    
    static let imprtFailedHeader = "Failed to import file!"
    static let imprtFailed = "Ensure that the file you imported is not corrupted and try again."
}

enum FSPaths {
    static let appContainers = "/var/mobile/Containers/Data/Application"
    static let containersRoot = "/var/mobile/Containers"
    static let media = "/var/mobile/Media"
    static let library = "/var/mobile/Library"
}

enum FSURL {
    // bs only
    static let containersRoot = URL(fileURLWithPath: FSPaths.containersRoot)
    static let library = URL(fileURLWithPath: FSPaths.library)
    static let prefs = FSURL.library.appendingPathComponent("Preferences")
    static let media = URL(fileURLWithPath: FSPaths.media)
    // wq + bs
    static let appContainers = URL(fileURLWithPath: FSPaths.appContainers)
    static let configProfiles = FSURL.sysGroup.appendingPathComponent("systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles")
    static let internalDaemons = URL(fileURLWithPath: "/var/mobile/Containers/Data/InternalDaemon")
    static let appPlugins = URL(fileURLWithPath: "/var/mobile/Containers/Data/PluginKitPlugin")
    static let appGroup = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup")
    // wq clamp
    static let systemData = URL(fileURLWithPath: "/var/containers/Data/System")
    static let sysGroup = URL(fileURLWithPath: "/var/containers/Shared/SystemGroup")
}

struct FMNavObj: Identifiable, Hashable {
    var id: String { url.path }
    let url: URL
    let isContainer: Bool
    let shouldGrant: Bool
}

func respring() {
    @StateObject var mgr = ErosionManager.shared
    mgr.shouldRespring = true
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

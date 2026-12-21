//
//  GlobalPrefsStore.swift
//  Erosion
//
//  Created by lunginspector on 12/20/26.
//

import SwiftUI
import Combine

enum GPURL {
    static let prefs = URL(fileURLWithPath: "/private/var/mobile/Library/Preferences/.GlobalPreferences.plist")
    static let prefsBackup = AppURL.backups.appendingPathComponent("GlobalPreferences_Backup.plist")
}

enum GPKey {
    // liquid glass
    static let lgFallback = "SolariumForceFallback"
    static let lgDisable = "com.apple.SwiftUI.DisableSolarium"
    
    static let lgSpecMot = "SBDisableSpecularEverywhereUsingLSSAssertion"
    static let lgOutRefr = "SolariumDisableOuterRefraction"
    static let lgHDR = "SolariumAllowHDR"
    
    static let lgIgnoreAppBuild = "com.apple.SwiftUI.IgnoreSolariumLinkedOnCheck"
    static let lgClock = "SBDisallowGlassTime"
    static let lgDock = "SBDisableGlassDock"
    
    // user interface
    static let rtl = "NSForceRightToLeftWritingDirection"
    static let ltr = "NSForceLeftToRightWritingDirection"
    static let uiBuildNum = "UIStatusBarShowBuildVersion"
    static let sbClockSec = "SBDisableClockIconSecondsHand"

    // system behavior
    static let sbHiddenIcons = "SBIconVisibility"
    static let metalHud = "MetalForceHudEnabled"
    static let spotlightWeb = "SBSearchDisabledDomains"
    static let droplets = "SBHardwareButtonHintDropletsAlwaysVisibleInSnapshots"
    static let keyFlick = "GesturesEnabled"

    // debug
    static let dbgMessages = "iMessageDiagnosticsEnabled"
    static let dbgContinuity = "IDSDiagnosticsEnabled"
    static let dbgFaceTime = "VCDiagnosticsEnabled"
    static let acccessoryDev = "AccessoryDeveloperEnabled"
    
    // date format
    static let timeFormat = "AppleICUTimeFormatStrings"
}

final class GPStore: ObservableObject {
    static let shared = GPStore()
    
    init() {}
    
    @Published var currentDict = [String: Any]()
    var timeFormat: String {
        get {
            let dict = currentDict["AppleICUTimeFormatStrings"] as? [String: Any]
            return dict?["1"] as? String ?? ""
        }
        set {
            if dateFormatBinding().wrappedValue {
                currentDict[GPKey.timeFormat] = ["1" : newValue]
            } else {
                currentDict.removeValue(forKey: GPKey.timeFormat)
            }
        }
    }
    
    func initTweak() throws {
        let data = try Data(contentsOf: GPURL.prefs)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        guard let dict = plist as? [String: Any] else { throw "failed to cast plist data" }
        currentDict = dict
        // create backup in case the og file gets destroyed
        if !fm.fileExists(atPath: GPURL.prefsBackup.path) {
            try data.write(to: GPURL.prefsBackup)
        }
    }
    
    // MARK: applying/reverting
    func apply() throws {
        let data = try PropertyListSerialization.data(fromPropertyList: currentDict, format: .xml, options: 0)
        try data.write(to: GPURL.prefs)
    }
    
    func revert() throws {
        let data = try Data(contentsOf: GPURL.prefsBackup)
        try data.write(to: GPURL.prefs)
    }
    
    // MARK: bindings
    func keyBinding(_ keys: [String], shouldInvert: Bool = false) -> Binding<Bool> {
        Binding(get: { [self] in
            (currentDict[keys[0]] as? Bool ?? false) != shouldInvert
        }, set: { [self] enabled in
            let enableVal = enabled != shouldInvert
            for key in keys {
                currentDict[key] = enableVal ? true : nil
            }
        })
    }
    
    func boolVal(_ key: String, shouldInvert: Bool = false) -> Bool {
        return (currentDict[key] as? Bool ?? false) != shouldInvert
    }
    
    func dateFormatBinding(_ enable: Bool = false) -> Binding<Bool> {
        Binding(get: { [self] in
            currentDict.contains(where: { $0.key == GPKey.timeFormat })
        }, set: { [self] enabled in
            if enabled {
                currentDict[GPKey.timeFormat] = ["1" : timeFormat]
            } else {
                currentDict.removeValue(forKey: GPKey.timeFormat)
            }
        })
    }
}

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
    // liquid glass (only works on 26)
    static let lgFallback = "SolariumForceFallback"
    static let lgDisable = "com.apple.SwiftUI.DisableSolarium"

    static let lgSpecMot = "SBDisableSpecularEverywhereUsingLSSAssertion"
    static let lgOutRefr = "SolariumDisableOuterRefraction"
    static let lgHDR = "SolariumAllowHDR"

    static let lgIgnoreAppBuild = "com.apple.SwiftUI.IgnoreSolariumLinkedOnCheck"
    static let lgClock = "SBDisallowGlassTime"
    static let lgDock = "SBDisableGlassDock"

    // time format
    static let timeFormat = "AppleICUTimeFormatStrings"

    // home screen
    static let iconFlyIn = "SBDisableIconFlyInAnimation"
    static let iconParallax = "SBDisableParallax"
    static let sbClockSec = "SBDisableClockIconSecondsHand"
    static let sbHiddenIcons = "SBIconVisibility"

    // lock screen & layout
    static let glassButtons = "SBDisallowGlassButtons"
    static let notifs = "SBHideNotifications"
    static let authLine = "SBShowAuthenticationEngineeringUI"
    static let rtl = "NSForceRightToLeftWritingDirection"
    static let ltr = "NSForceLeftToRightWritingDirection"

    // status bar
    static let uiBuildNum = "UIStatusBarShowBuildVersion"
    static let overrides = "SBShowStatusBarOverridesForRecording"
    static let rsrp = "SBShowRSSI"
    static let islandDisable = "SBSuppressDynamicIslandCompletely"
    static let breadcrumb = "SBNeverBreadcrumb"
    
    // overlays
    static let droplets = "SBHardwareButtonHintDropletsAlwaysVisibleInSnapshots"
    static let metalHud = "MetalForceHudEnabled"
    static let keyFlick = "GesturesEnabled"

    // locking behavior
    static let autoDim = "SBDisableAutoDim"
    static let autoDimAC = "SBDontDimOrLockOnAC"
    static let autoLockRespring = "SBDontLockAfterCrash"
    static let dontLockEver = "SBDontLockEver"

    // system behavior
    static let forceLandscapeApps = "SBLandscapeOverrideEnabled"
    static let lpAlerts = "SBHideLowPowerAlerts"
    static let actionButtonCapture = "SBSimulateCaptureButtonUsingActionButton"

    // debugging
    static let dbgMessages = "iMessageDiagnosticsEnabled"
    static let dbgContinuity = "IDSDiagnosticsEnabled"
    static let dbgFaceTime = "VCDiagnosticsEnabled"
    static let acccessoryDev = "AccessoryDeveloperEnabled"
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

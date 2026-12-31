//
//  OTAView.swift
//  Erosion
//
//  Created by lunginspector on 12/30/26.
//

import SwiftUI

enum OTAURL {
    static let mobileasset = FSURL.prefs.appendingPathComponent("com.apple.MobileAsset.plist")
}

struct OTAView: View {
    let otaBlockKeys: [String: Any] = [
        "MobileAssetServerURL-com.apple.MobileAsset.MobileSoftwareUpdate.UpdateBrain" : "https://mesu.apple.com/assets/tvOS26DeveloperSeed",
        "MobileAssetSUAllowOSVersionChange" : false,
        "MobileAssetSUAllowSameVersionFullReplacement" : false,
        "MobileAssetServerURL-com.apple.MobileAsset.RecoveryOSUpdate" : "https://mesu.apple.com/assets/tvOS26DeveloperSeed",
        "MobileAssetServerURL-com.apple.MobileAsset.RecoveryOSUpdateBrain" : "https://mesu.apple.com/assets/tvOS26DeveloperSeed",
        "MobileAssetServerURL-com.apple.MobileAsset.SoftwareUpdate" : "https://mesu.apple.com/assets/tvOS26DeveloperSeed",
        "MobileAssetAssetAudience" : "0fded8f8-415e-4dd2-8924-02fd0fcd4f74"
    ]
    @State private var maCurrentDict = [String: Any]()
    
    var body: some View {
        List {
            Section {
                Button("Enable OTA Updates") {
                    revert()
                }
                Button("Disable OTA Updates") {
                    apply()
                }
            } footer: {
                Text("If you've ever blocked OTA updates before with either a profile or another tool, revert that blocker before applying this one. Otherwise, these buttons will (likely) be useless. Also, make sure beta updates are not enabled when using this OTA blocker.")
            }
        }
        .navigationTitle("Software Updates")
        .adaptiveListMargin()
    }
    
    func initTweak() {
        if let data = try? Data(contentsOf: OTAURL.mobileasset),
            let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] {
            maCurrentDict = plist
        }
    }
    
    func apply() {
        for key in otaBlockKeys.keys {
            maCurrentDict[key] = otaBlockKeys[key]
        }
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: maCurrentDict, format: .xml, options: 0)
            try data.write(to: OTAURL.mobileasset)
            print("(ota) successfully applied tweaks!")
            Alertinator.shared.alert(title: AppMsg.applyHeader, body: AppMsg.reboot)
        } catch {
            print("(ota) failed to apply tweaks: \(error)")
            Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
        }
    }
    
    func revert() {
        for key in otaBlockKeys.keys {
            maCurrentDict.removeValue(forKey: key)
        }
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: maCurrentDict, format: .xml, options: 0)
            try data.write(to: OTAURL.mobileasset)
            print("(ota) successfully reverted tweaks!")
            Alertinator.shared.alert(title: AppMsg.applyHeader, body: AppMsg.reboot)
        } catch {
            print("(ota) failed to revert tweaks: \(error)")
            Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
        }
    }
}

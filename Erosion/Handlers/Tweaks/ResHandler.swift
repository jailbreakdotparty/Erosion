//
//  ResHandler.swift
//  Erosion
//
//  Created by lunginspector on 12/21/26.
//

import SwiftUI
import Combine

enum RSURL {
    static let plist = URL(fileURLWithPath: "/var/mobile/Library/Preferences/com.apple.iokit.IOMobileGraphicsFamily.plist")
}

enum RSMsg {
    static let applyWarn = "If your device does not seem to turn back on after respringing, don't panic! Force-reboot your iPhone, and then go into Erosion immediately after and revert the tweak.\n\nYour resolution, regardless, will revert after rebooting. Respring to bring it back."
    static let customResWarn = "Setting a custom resolution is very dangerous! Incorrect values can cause your device to not display anything after a respring."
}

struct ResOption: Identifiable, Hashable {
    var id: String { name }
    var name: String
    var height: Int
    var width: Int
}

struct ResOptions {
    static let iphone = [
        ResOption(name: "Air", height: 2736, width: 1260),
        ResOption(name: "16/17/18 Pro Max", height: 2868, width: 1320),
        ResOption(name: "16/17/18 Pro", height: 2622, width: 1206),
        ResOption(name: "15/16 Plus, 14/15 Pro Max", height: 2796, width: 1290),
        ResOption(name: "14/15 Pro, 15, 16", height: 2556, width: 1179),
        ResOption(name: "14 Plus/13 Pro Max", height: 2778, width: 1284),
        ResOption(name: "12/12 Pro, 13/13 Pro, 14, 16/17e", height: 2532, width: 1170),
        ResOption(name: "12/13 mini", height: 2340, width: 1080),
        ResOption(name: "XS Max/11 Pro Max", height: 2688, width: 1242),
        ResOption(name: "X, XS, 11 Pro", height: 2436, width: 1125),
        ResOption(name: "XR/11", height: 1792, width: 828),
        ResOption(name: "SE 2/3", height: 1334, width: 750)
    ]
}

final class ResHandler: ObservableObject {
    static let shared = ResHandler()
    
    @Published var currentDict = [String: Any]()
    @Published var customResSet = false
    @Published var chosenRes = ResOptions.iphone[0] {
        didSet {
            height = chosenRes.height
            width = chosenRes.width
        }
    }
    // i don't trust that anyone is gonna use this responsibily, so i'm clamping like this intentionally.
    @Published var height = Int(UIScreen.main.nativeBounds.height) {
        didSet {
            if height > 2868 || height < 1334 {
                height = oldValue
            } else {
                currentDict["canvas_height"] = height
            }
        }
    }
    @Published var width = Int(UIScreen.main.nativeBounds.width) {
        didSet {
            if width > 1320 || width < 750 {
                width = oldValue
            } else {
                currentDict["canvas_width"] = width
            }
        }
    }
    
    init() {}
    
    // the system doesn't add this plist by default, so it's cool if it doesn't exist yet
    func initTweak() -> Bool {
        if !fm.isReadableFile(atPath: RSURL.plist.path) {
            print("(rs) iokit plist is not writable, init failed...")
            return false
        }
        if let data = try? Data(contentsOf: RSURL.plist),
            let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
            let dict = plist as? [String: Any] {
            height = dict["canvas_height"] as? Int ?? height
            width = dict["canvas_width"] as? Int ?? width
            currentDict = dict
        } else {
            print("(rs) iokit plist does not exist, using template dict...")
            let dict = [
                "canvas_height": height,
                "canvas_width": width
            ]
            currentDict = dict
        }
        if let index = ResOptions.iphone.firstIndex(where: { $0.height == height && $0.width == width }) {
            chosenRes = ResOptions.iphone[index]
        } else {
            customResSet = true
        }
        return true
    }
    
    func apply() throws {
        let data = try PropertyListSerialization.data(fromPropertyList: currentDict, format: .xml, options: 0)
        try data.write(to: RSURL.plist)
    }
    
    func revert() throws {
        try fm.removeItem(at: RSURL.plist)
    }
}

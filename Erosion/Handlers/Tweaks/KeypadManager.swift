//
//  KeypadManager.swift
//  Erosion
//
//  Created by lunginspector on 8/27/26.
//

import Combine
import Foundation
import UIKit

enum KPMsg {
    static let mpApply = "For changes to take effect, open the Phone app and change the appearance until your custom keys show up. You can also restart your device. Do NOT force kill the Phone app!"
    static let lsApply = "Your custom keypad is already applied to the lockscreen. You do not need to respring or reboot."
    static let mpRevert = "To properly revert this tweak, open the Phone app and change the appearance at least once."
    static let imprtFailed = "Make sure that this is a valid keypad theme, and then try again."
}

enum KeypadID: String, CaseIterable {
    case one, two, three, four, five, six, seven, eight, nine, star, zero, pound
}

struct KeypadItem: Identifiable, Equatable {
    let id = UUID()
    var kpID: KeypadID
    var imgData = Data()
    var ogImgData = Data()
}

enum KPOption {
    case phone, lockscreen
    
    var kpFiles: [String] {
        switch self {
        case .phone: return ["--mask.png", "--white.png", "-hi-mask.png", "-hi-white.png", "--white-bold.png", "--mask-bold.png"]
        case .lockscreen: return ["--white.png"]
        }
    }
    
    var emptyArray: [KeypadItem] {
        switch self {
        case .phone: return [KeypadItem(kpID: KeypadID.one), KeypadItem(kpID: KeypadID.two), KeypadItem(kpID: KeypadID.three), KeypadItem(kpID: KeypadID.four), KeypadItem(kpID: KeypadID.five), KeypadItem(kpID: KeypadID.six), KeypadItem(kpID: KeypadID.seven), KeypadItem(kpID: KeypadID.eight), KeypadItem(kpID: KeypadID.nine), KeypadItem(kpID: KeypadID.star), KeypadItem(kpID: KeypadID.zero), KeypadItem(kpID: KeypadID.pound)]
        case .lockscreen: return [KeypadItem(kpID: KeypadID.one), KeypadItem(kpID: KeypadID.two), KeypadItem(kpID: KeypadID.three), KeypadItem(kpID: KeypadID.four), KeypadItem(kpID: KeypadID.five), KeypadItem(kpID: KeypadID.six), KeypadItem(kpID: KeypadID.seven), KeypadItem(kpID: KeypadID.eight), KeypadItem(kpID: KeypadID.nine), KeypadItem(kpID: KeypadID.zero)]
        }
    }
}

enum KPSize: Int, CaseIterable {
    case defSize, small, medium, large, custom
    
    var float: CGFloat {
        switch self {
        case .small: return CGFloat(150)
        case .medium: return CGFloat(205)
        case .large: return CGFloat(225)
        default: return CGFloat(0)
        }
    }
    
    var label: String {
        switch self {
        case .defSize: return "Default"
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .custom: return "Custom"
        }
    }
}

enum KPSizeLimits {
    static let min = CGFloat(50)
    static let max = CGFloat(2500)
}

let kph = KPFileNameHelpers()
class KPFileNameHelpers {
    func fileNames(for option: KPOption, withKey key: KeypadID, fileRegCode: String) -> [String] {
        let keyNum: String
        switch key {
        case .one: keyNum = "-1-"
        case .two: keyNum = "-2-A B C"
        case .three: keyNum = "-3-D E F"
        case .four: keyNum = "-4-G H I"
        case .five: keyNum = "-5-J K L"
        case .six: keyNum = "-6-M N O"
        case .seven: keyNum = "-7-P Q R S"
        case .eight: keyNum = "-8-T U V"
        case .nine: keyNum = "-9-W X Y Z"
        case .star: keyNum = "-*-"
        case .zero: keyNum = option == .lockscreen ? "-0-" : "-0-+"
        case .pound: keyNum = "-#-"
        }
        
        return option.kpFiles.map { fileRegCode + keyNum + $0 }
    }
    
    func accentedFileName(for option: KPOption, withKey key: KeypadID, fileRegCode: String) -> String {
        let fileNames = fileNames(for: option, withKey: key, fileRegCode: fileRegCode)
        if option == .lockscreen { return fileNames[0] }
        
        let isDark = UIScreen.main.traitCollection.userInterfaceStyle == .dark
        return fileNames[isDark ? 1 : 0]
    }
    
    func getFileRegCode(at tpURL: URL) -> String? {
        if let tpURLs = try? fm.contentsOfDirectory(at: tpURL, includingPropertiesForKeys: nil, options: .skipsHiddenFiles) {
            if let split = tpURLs.first?.lastPathComponent.split(separator: "-") {
                return split.map { String($0) }[0]
            }
        }
        return nil
    }
}

// at first, you may think: "hey lunginspector, what the FUCK is this?"
// now, i thought this manager and the way the ui state was handled was a bit pscyhotic too, but now i realize that it's actually genius. you see, since the architecture for both keypads are very similar, when it comes to importing, editing, and applying, it would be pointless to make two managers. that would be a lot of boilerplate/get messy very quickly. so why not just have one shared instance that has functions that work for both keypads and then connect everything together with a bunch of computated properties? somehow, there is not a race condition with this shit. i mean this is literally being held together by hopes and dreams (look at how everything is handled in KeypadView). but it works so yayy! -lunginspector 12/28/26
let kp = KeypadManager()
final class KeypadManager: ObservableObject {
    static let shared = KeypadManager()
    
    @Published var currentKPOpt = KPOption.lockscreen
    
    @Published var mpKeypad = [KeypadItem]()
    @Published var lsKeypad = [KeypadItem]()
    
    @Published var mpSize = KPSize.defSize
    @Published var mpCustW = 0
    @Published var mpCustH = 0
    
    @Published var lsSize = KPSize.defSize
    @Published var lsCustW = 0
    @Published var lsCustH = 0
    
    private var keypadRoot: String {
        if currentKPOpt == .phone {
            if let mpContainerHash = UserDefaults.standard.value(forKey: "mpContainerHash") as? String {
                return "/var/mobile/Containers/Data/Application/\(mpContainerHash)"
            }
        }
        return "/var/mobile"
    }
    private var fileRegCode: String {
        let mpContainerHash = UserDefaults.standard.value(forKey: "mpContainerHash") as? String ?? ""
        return kph.getFileRegCode(at: URL(fileURLWithPath: "/var/mobile/Library/Caches/TelephonyUI-10")) ?? kph.getFileRegCode(at: URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/\(mpContainerHash)/Library/Caches/TelephonyUI-10")) ?? "other"
    }
    private var keypadFilesURL: URL {
        return URL(fileURLWithPath: keypadRoot).appendingPathComponent("Library/Caches/TelephonyUI-10")
    }
    private var currentKeypad: [KeypadItem] {
        get {
            switch currentKPOpt {
            case .phone: return mpKeypad
            case .lockscreen: return lsKeypad
            }
        }
        set {
            switch currentKPOpt {
            case .phone: mpKeypad = newValue
            case .lockscreen: lsKeypad = newValue
            }
        }
    }
    var currentSize: KPSize {
        get {
            switch currentKPOpt {
            case .lockscreen: return lsSize
            case .phone: return mpSize
            }
        }
        set {
            switch currentKPOpt {
            case .lockscreen: lsSize = newValue
            case .phone: mpSize = newValue
            }
        }
    }
    var currentCustW: Int {
        get {
            switch currentKPOpt {
            case .lockscreen: return lsCustW
            case .phone: return mpCustW
            }
        }
        set {
            switch currentKPOpt {
            case .lockscreen: lsCustW = newValue
            case .phone: mpCustW = newValue
            }
        }
    }
    var currentCustH: Int {
        get {
            switch currentKPOpt {
            case .lockscreen: return lsCustH
            case .phone: return mpCustH
            }
        }
        set {
            switch currentKPOpt {
            case .lockscreen: lsCustH = newValue
            case .phone: mpCustH = newValue
            }
        }
    }
    
    init() {
        if mpKeypad.isEmpty { mpKeypad = KPOption.phone.emptyArray }
        if lsKeypad.isEmpty { lsKeypad = KPOption.lockscreen.emptyArray }
    }
    
    // MARK: actually write into the system
    func applyKeypadItems() -> Bool {
        // sorta scuffed, likely will fix this later
        do {
            for item in currentKeypad {
                let files = kph.fileNames(for: currentKPOpt, withKey: item.kpID, fileRegCode: fileRegCode)
                for fileName in files {
                    let targetURL = keypadFilesURL.appendingPathComponent(fileName)
                    try item.imgData.write(to: targetURL)
                }
            }
            
            print("(kp) successfully applied keypad! current=\(currentKPOpt)")
            return true
        } catch {
            print("(kp) failed to apply keypad (current=\(currentKPOpt)): \(error.localizedDescription)")
            return false
        }
    }
    
    func resetKeypadItems() -> Bool {
        do {
            let files = try fm.contentsOfDirectory(at: keypadFilesURL, includingPropertiesForKeys: [])
            for fileURL in files {
                try Data().write(to: fileURL)
            }
            clearKeypads()
            return true
        } catch {
            print("(kp) failed to reset keypad items (current=\(currentKPOpt)): \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: handle UI
    func updateKeypadItem(forID id: KeypadID, withData data: Data, ogData: Data? = nil) {
        if let index = currentKeypad.firstIndex(where: { $0.kpID == id }) {
            currentKeypad[index].imgData = data
            if let data = ogData {
                currentKeypad[index].ogImgData = data
            }
        }
    }
    
    func clearKeypads() {
        for keypad in currentKeypad {
            if let index = currentKeypad.firstIndex(where: { $0.id == keypad.id }) {
                currentKeypad[index].ogImgData = Data()
                currentKeypad[index].imgData = Data()
            }
        }
    }
    
    func getCurrentKeypads(saveOgData: Bool = false) {
        let filesURL = URL(fileURLWithPath: keypadRoot).appendingPathComponent("Library/Caches/TelephonyUI-10")
        for keypad in currentKeypad {
            let fileName = kph.accentedFileName(for: currentKPOpt, withKey: keypad.kpID, fileRegCode: fileRegCode)
            let url = filesURL.appendingPathComponent(fileName)
            
            do {
                let data = try Data(contentsOf: url)
                let imgData = {
                    switch currentSize {
                    case .defSize: return resizeAndRet(withData: data, isDefault: true)
                    case .custom: return resizeAndRet(withData: data, customSize: CGSize(width: currentCustW, height: currentCustH))
                    default: return resizeAndRet(withData: data, newSize: currentSize.float)
                    }
                }()
                if saveOgData {
                    updateKeypadItem(forID: keypad.kpID, withData: imgData, ogData: imgData)
                } else {
                    updateKeypadItem(forID: keypad.kpID, withData: imgData)
                }
            } catch {
                print("(kp) failed to load for key \(fileName): \(error)")
            }
        }
    }
    
    // MARK: modify image scales and appearances
    func resizeAndRet(withData data: Data, newSize: CGFloat = CGFloat(0), customSize: CGSize? = nil, shallCircle: Bool = false, isDefault: Bool = false) -> Data {
        if let image = UIImage(data: data) {
            var width = isDefault ? image.size.width : customSize?.width ?? newSize
            var height = isDefault ? image.size.height: customSize?.height ?? newSize
            width = min(max(width, KPSizeLimits.min), KPSizeLimits.max)
            height = min(max(height, KPSizeLimits.min), KPSizeLimits.max)
            let resized = image.resized(to: CGSize(width: width, height: height), shouldCircle: shallCircle)
            if let newData = resized.pngData() {
                return newData
            }
        }
        return data
    }
    
    func changeSizeOfKeypads() {
        for kpItem in currentKeypad {
            let data = kpItem.ogImgData
            let imgData = {
                switch currentSize {
                case .defSize: return resizeAndRet(withData: data, isDefault: true)
                case .custom: return resizeAndRet(withData: data, customSize: CGSize(width: currentCustW, height: currentCustH))
                default: return resizeAndRet(withData: data, newSize: currentSize.float)
                }
            }()
            updateKeypadItem(forID: kpItem.kpID, withData: imgData)
        }
    }
    
    func maskKeysIntoCircle() {
        for kpItem in currentKeypad {
            let data = kpItem.ogImgData
            let imgData = {
                switch currentSize {
                case .defSize: return resizeAndRet(withData: data, shallCircle: true, isDefault: true)
                case .custom: return resizeAndRet(withData: data, customSize: CGSize(width: currentCustW, height: currentCustH), shallCircle: true)
                default: return resizeAndRet(withData: data, newSize: currentSize.float, shallCircle: true)
                }
            }()
            updateKeypadItem(forID: kpItem.kpID, withData: imgData)
        }
    }
    
    // MARK: i hate you.
    // by far the most annoying piece of swift i've ever had to write. but, it works how it should, so i'm happy.
    // -lunginspector, 9/11/26
    func importTheme(fromURL fileURL: URL) -> Bool {
        do {
            // create a temp dir for extraction
            var filesURL = URL.temporaryDirectory.appendingPathComponent(fileURL.deletingPathExtension().lastPathComponent + "_\(UUID())_EROSIONTMP")
            try fm.createDirectory(at: filesURL, withIntermediateDirectories: true)
            try Compression.shared.extract(path: fileURL, to: filesURL)
            let dirURLs = try fm.contentsOfDirectory(at: filesURL, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
            if dirURLs.count < 1 {
                throw "no files found inside of extracted folder!"
            } else if dirURLs.count == 1 {
                filesURL = filesURL.appendingPathComponent(dirURLs[0].lastPathComponent)
            } else {
                if let index = dirURLs.firstIndex(where: { $0.lastPathComponent == "TelephonyUI-8" || $0.lastPathComponent == "TelephonyUI-9" || $0.lastPathComponent == "TelephonyUI-10" }) {
                    filesURL = filesURL.appendingPathComponent(dirURLs[index].lastPathComponent)
                } else {
                    throw "no telephonyui folders found inside of extracted folder!"
                }
            }
            // once extracted, see if each file inside is a properly-named key image and set it based on the device's appearance
            var replaceCount = 0
            let fileURLs = try fm.contentsOfDirectory(at: filesURL, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
            for fileURL in fileURLs {
                let split = fileURL.lastPathComponent.split(separator: "-").map { String($0) }
                //print(split)
                let fileForAppr = UIScreen.main.traitCollection.userInterfaceStyle == .dark ? "white" : "mask"
                // for appearance - get appearance for key ("white"-dark, "mask"-light) and see if it matches the current appearance too
                let apprName = {
                    if split.indices.contains(3) {
                        let appearance = split[3].split(separator: ".")[0]
                        if appearance == fileForAppr {
                            return split[3]
                        }
                    }
                    if split.indices.contains(2) {
                        let appearance = split[2].split(separator: ".")[0]
                        if appearance == fileForAppr {
                            return split[2]
                        }
                    }
                    return ""
                }()
                //print(apprName)
                if split.indices.contains(1) {
                    // lookup for key
                    let keyNum = split[1]
                    //print("(kp) fileName: \(fileURL.lastPathComponent), keyNum: \(keyNum), appearance: \(appearance), fileForAppr: \(fileForAppr), apprName: \(apprName)")
                    // check if that's the appearance we actually want
                    if let id = KeypadID.allCases.first(where: { kph.fileNames(for: currentKPOpt, withKey: $0, fileRegCode: fileRegCode).contains { $0.contains(keyNum) && $0.contains(apprName) }}) {
                        //print("(kp) found image! lookup: \(keyNum), fileName: \(fileURL.lastPathComponent)")
                        let data = try Data(contentsOf: fileURL)
                        updateKeypadItem(forID: id, withData: data, ogData: data)
                        replaceCount += 1
                    }
                }
            }
            if replaceCount < 1 {
                throw "the file was unzipped as a proper passtheme, but no keys were found?"
            }
            print("(kp) successfully imported theme! fileName: \(fileURL.lastPathComponent), imported keys: \(replaceCount)")
            return true
        } catch {
            print("(kp) failed to import theme: \(error)")
        }
        return false
    }
}

extension UIImage {
    func resized(to size: CGSize, scale: CGFloat = 1.0, shouldCircle: Bool = false) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false

        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let ctx = context.cgContext

            if shouldCircle {
                ctx.addEllipse(in: CGRect(origin: .zero, size: size))
                ctx.clip()

                let fillScale = max(size.width / self.size.width, size.height / self.size.height)
                let drawSize = CGSize(width: self.size.width * fillScale, height: self.size.height * fillScale)
                let origin = CGPoint(
                    x: (size.width - drawSize.width) / 2,
                    y: (size.height - drawSize.height) / 2
                )
                draw(in: CGRect(origin: origin, size: drawSize))
            } else {
                draw(in: CGRect(origin: .zero, size: size))
            }
        }
    }
}

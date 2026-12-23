//
//  DeviceInfoHelpers.swift
//  Erosion
//
//  Created by lunginspector on 8/14/26.
//

import Foundation

import UIKit

let vrs = ProcessInfo.processInfo.operatingSystemVersion

// why does this only check for 27.x? well, since worse_query had more limitiations on ios 26 than it did on 27, as it had less paths it could access.
// this means that blobswap can be a direct replacement to worse_query for ios 26 devices!
func wqSupported() -> Bool {
    switch vrs.majorVersion {
    case 27:
        if vrs.minorVersion > 2 {
            return buildNumber() == "24C5037i"
        }
        return true
    default: return false
    }
}

// ios 18 and below do not support getting access to /var/mobile/Library, so a gate like this is needed.
func librarySupported() -> Bool {
    switch vrs.majorVersion {
    case 26, 27: return true
    default: return false
    }
}

func isSupported() -> Bool {
    // this will be re-enabled once blobswap gets patched.
    return true
    /*
    switch vrs.majorVersion {
    case 26:
        if vrs.minorVersion == 7 && vrs.patchVersion > 3 {
            return false
        } else if vrs.minorVersion > 7 {
            return false
        }
        return true
    case 27:
        if vrs.minorVersion > 2 {
            return buildNumber() == "24C5037i"
        }
        return true
    default: return false
    }
     */
}

func isDuo() -> Bool {
    return machineName() == "iPhone19,4"
}

func isPad() -> Bool {
    return UIDevice.current.userInterfaceIdiom == .pad
}

func doubleSysVrs() -> Double {
    let pieces = [String(vrs.majorVersion), String(vrs.minorVersion)]
    let combined = pieces.joined(separator: ".")
    return Double(combined) ?? 0.0
}

// device info getters
func machineName() -> String {
    var systemInfo = utsname()
    uname(&systemInfo)
    let machineMirror = Mirror(reflecting: systemInfo.machine)
    return machineMirror.children.reduce("") { identifier, element in
        guard let value = element.value as? Int8, value != 0 else { return identifier }
        return identifier + String(UnicodeScalar(UInt8(value)))
    }
}

func buildNumber() -> String {
    var versString = [CChar](repeating: 0, count: 16)
    var versStringLen = size_t(versString.count - 1)
    let res = sysctlbyname("kern.osversion", &versString, &versStringLen, nil, 0)
    if res == 0, let buildNum = String(validatingUTF8: versString) {
        return buildNum
    }
    return "Unknown"
}

//
//  FilosHelpers.swift
//  Filos
//
//  Created by lunginspector on 7/22/26.
//

import SwiftUI

// skidded from worse_query. thx forcequit 1000x!!
func getBIDFromXattr(_ url: URL) -> String? {
    //print("(fs) attempting to get xattr for \(url.path)...")
    var buf = [CChar](repeating: 0, count: 512)
    let len = getxattr(url.path, doubleSysVrs() >= 27.2 ? "com.apple.containermanager.identity" : "com.apple.containermanager.identifier", &buf, 511, 0, 0)
    
    if len < 0 {
        //print("(fs) failed to read xattr: \(String(cString: strerror(errno))) (errno \(errno))")
        return nil
    }
    
    if doubleSysVrs() >= 27.2 {
        let str = String(cString: buf)
        if str.isEmpty { return nil }
        
        let array = str.split(separator: "\n").map(String.init)
        guard let last = array.last else { return nil }
        return last.replacingOccurrences(of: "identifier: ", with: "")
    } else {
        let bid = String(cString: buf)
        
        if !bid.isEmpty {
            return bid
        }
    }
    return nil
}

enum SysBID {
    static var phone = "com.apple.mobilephone"
    static var poster = "com.apple.PosterBoard"
}

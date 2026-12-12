//
//  UpdateChecker.swift
//  Erosion
//
//  Created by Skadz on 12/11/26.
//

import Foundation
import Combine

struct AvailableUpdate: Decodable {
    var name: String
    var description: String
    var url: URL
}

enum UpdateCheckStatus {
    case upToDate
    case failed
    case idle
    
    var buttonText: String {
        switch self {
        case .upToDate:
            return "Up to date."
        case .failed:
            return "Failed to check for updates!"
        case .idle:
            return "Check for Updates"
        }
    }
}

final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()
    
    private var hasChecked = false
    
    @Published var availableUpdate: AvailableUpdate? = nil
    @Published var status: UpdateCheckStatus = .idle
    
    @MainActor
    func getLatestUpdate(force: Bool = false) async {
        if !force {
            if hasChecked { return }
            if !UserDefaults.standard.bool(forKey: "autoUpdateChecker") {
                hasChecked = true
                return
            }
        }
        hasChecked = true
            
        var request = URLRequest(url: URL(string: "https://jailbreak.party/erosion/latest.json")!) // Skadz 2026-12-11: debug url for now, should prolly be on github repo when this all gets finalized
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 8
        
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let update = try? JSONDecoder().decode(AvailableUpdate.self, from: data) else { status = .failed; return }
        
//         print("[UpdateChecker] Got update: \(update.name), \(update.url.absoluteString)")
        
        let parts: (String) -> [Int] = { version in
            version.drop(while: { !$0.isNumber }).split(separator: ".").map { Int($0) ?? 0 }
        }
        let remote = parts(update.name)
        let local = parts(AppInfo.appVersion)
        
        for i in 0..<max(remote.count, local.count) {
            let r = i < remote.count ? remote[i] : 0
            let l = i < local.count ? local[i] : 0
            if r != l {
                if r > l {
                    availableUpdate = update
                    return
                }
                break
            }
        }
        status = .upToDate
    }
}

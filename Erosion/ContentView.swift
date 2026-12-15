//
//  ContentView.swift
//  Erosion
//
//  Created by lunginspector on 8/14/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("ogMachineName") var ogMachineName = ""
    @EnvironmentObject var mgr: ErosionManager
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    LogView()
                        .modifier(TerminalPlatter())
                } header: {
                    HeaderLabel("Logs", symbol: "apple.terminal")
                } footer: {
                    Text("Made with love by the [jailbreak.party](https://jailbreak.party) team.\nJoin our [Discord!](https://jailbreak.party/discord)")
                }
                
                Section {
                    Button("Respring") {
                        mgr.shouldRespring = true
                    }
                } header: {
                    HeaderLabel("Actions", symbol: "gear")
                }
            }
            .navigationTitle("Erosion")
            .listStyle(.insetGrouped)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Label("Settings", systemImage: "gear")
                            .labelStyle(.iconOnly)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear {
                if ogMachineName.isEmpty {
                    ogMachineName = machineName()
                }
                if let bookmark = UserDefaults.standard.value(forKey: "carrierBM") as? Data {
                    bs_set_carrier(bookmark)
                    let _ = bs.grantAccess(FSPaths.containersRoot)
                } else {
                    let folderURL = URL.documentsDirectory.appendingPathComponent("CarrierMarker_DoNotDelete")
                    try? fm.createDirectory(at: folderURL, withIntermediateDirectories: true)
                    
                    let res = bs.setCarrier(folderURL)
                    if res {
                        let _ = bs.grantAccess(FSPaths.containersRoot)
                    } else {
                        Alertinator.shared.alert(title: "Failed to set carrier!", body: "Most tweaks will not work properly. There is a good chance you signed Erosion incorrectly", actionLabel: "I understand and will sign the app properly.", action: {})
                    }
                }
                if mgr.pbContainerHash.isEmpty || mgr.mpContainerHash.isEmpty {
                    guard var dirs = try? fm.contentsOfDirectory(atPath: FSURL.appContainers.path) else {
                        print("(bs) failed to get container hashes: couldn't get container directories.")
                        return
                    }
                    dirs = dirs.map {
                        FSURL.appContainers.path + "/" + $0
                    }
                    if fm.isWritableFile(atPath: dirs.first ?? "") {
                        print("yeah it is writable so like, we should be good?")
                    }
                    mgr.pbContainerHash = fsHandlers.getContainerPath(dirs, forMatch: SysBID.poster, hashOnly: true) ?? ""
                    mgr.mpContainerHash = fsHandlers.getContainerPath(dirs, forMatch: SysBID.phone, hashOnly: true) ?? ""
                }
            }
        }
    }
    
    /*
    func getHashesRamp(increment: Int = 2400000, maxAttempts: Int = 4) -> Bool {
        var currentInode = 100000
        for att in 1...maxAttempts {
            print("(fs) trying to get container hashes with inode \(currentInode)...")
            if mgr.fetchContainerHashes(withInode: currentInode) {
                mgr.isFetching = false
                return true
            }
            guard att < maxAttempts else { break }
            print("(fs) failed to get hashes! retrying with higher inode...")
            currentInode += increment
        }
        return false
    }
     */
}

#Preview {
    ContentView()
}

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
                if mgr.pbContainerHash.isEmpty || mgr.mpContainerHash.isEmpty {
                    DispatchQueue.global(qos: .userInitiated).async {
                        mgr.isFetching = true
                        let _ = getHashesRamp()
                        mgr.isFetching = false
                    }
                }
            }
        }
    }
    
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
}

#Preview {
    ContentView()
}

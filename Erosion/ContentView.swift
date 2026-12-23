//
//  ContentView.swift
//  Erosion
//
//  Created by lunginspector on 8/14/26.
//

import SwiftUI

struct ContentView: View {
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
                        respring()
                    }
                    
                    Button("Test TOCTOU") {
                        let res = wq.grantAccess(path: MGURL.fsGestaltURL.deletingLastPathComponent().path)
                        if !res.0 {
                            print("failed to get write access!")
                        }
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
        }
    }
}

#Preview {
    ContentView()
}

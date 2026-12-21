//
//  TweaksView.swift
//  Erosion
//
//  Created by lunginspector on 8/26/26.
//

import SwiftUI


struct TweaksView: View {
    @AppStorage("pbContainerHash") private var pbContainerHash = ""
    @AppStorage("mpContainerHash") private var mpContainerHash = ""
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("Custom Wallpapers", destination: PosterBoardView()).disabled(pbContainerHash.isEmpty)
                    NavigationLink("Dialer Themer", destination: KeypadView()).disabled(mpContainerHash.isEmpty)
                } header: {
                    HeaderLabel("Theming", symbol: "paintbrush")
                } footer: {
                    if pbContainerHash.isEmpty || mpContainerHash.isEmpty {
                        Text("It seems like one or more tweaks is not avaliable. Go to Settings to fix this.")
                    }
                }
                
                Section {
                    if wqSupported() {
                        NavigationLink("MobileGestalt", destination: GestaltView())
                        NavigationLink("Config Tweaks", destination: ConfigView())
                        NavigationLink("File Operations", destination: OperationsView())
                    }
                    if librarySupported() {
                        NavigationLink("Liquid Glass", destination: LiquidGlassView())
                        NavigationLink("Preferences", destination: PrefsView())
                    }
                } header: {
                    HeaderLabel("System", symbol: "gear")
                }
            }
            .navigationTitle("Tweaks")
        }
    }
}

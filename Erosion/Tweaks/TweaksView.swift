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
                    NavigationLink("Keypad Themer", destination: KeypadView()).disabled(mpContainerHash.isEmpty)
                    if librarySupported() {
                        NavigationLink("Liquid Glass", destination: LiquidGlassView())
                        if !isPad() && !isDuo() { NavigationLink("Resolution", destination: ResolutionView()) }
                    }
                } header: {
                    HeaderLabel("Theming & Appearance", symbol: "paintbrush")
                } footer: {
                    if pbContainerHash.isEmpty || mpContainerHash.isEmpty {
                        Text("It seems like one or more tweaks is not avaliable. It is likely that you installed Erosion incorrectly.")
                    }
                }
                
                if librarySupported() {
                    Section {
                        if wqSupported() {
                            NavigationLink("MobileGestalt", destination: GestaltView())
                            NavigationLink("Configurations", destination: ConfigView())
                        }
                        NavigationLink("Preferences", destination: PrefsView())
                    } header: {
                        HeaderLabel("Device Features", symbol: "iphone")
                    }
                }
                
                Section {
                    if librarySupported() { NavigationLink("Software Updates", destination: OTAView()) }
                    NavigationLink("File Operations", destination: OperationsView())
                } header: {
                    HeaderLabel("System", symbol: "gear")
                }
            }
            .navigationTitle("Tweaks")
        }
    }
}

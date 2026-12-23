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
                    if librarySupported() { NavigationLink("Liquid Glass", destination: LiquidGlassView()) }
                } header: {
                    HeaderLabel("Theming & Appearance", symbol: "paintbrush")
                } footer: {
                    if pbContainerHash.isEmpty || mpContainerHash.isEmpty {
                        Text("It seems like one or more tweaks is not avaliable. It is likely that you installed Erosion incorrectly.")
                    }
                }
                
                if librarySupported() {
                    Section {
                        NavigationLink("Preferences", destination: PrefsView())
                        if UIDevice.current.userInterfaceIdiom == .phone && machineName() != "iPhone19,4" { NavigationLink("Resolution", destination: ResolutionView()) }
                        if wqSupported() {
                            NavigationLink("MobileGestalt", destination: GestaltView())
                            NavigationLink("Config Tweaks", destination: ConfigView())
                            NavigationLink("File Operations", destination: OperationsView())
                        }
                    } header: {
                        HeaderLabel("System", symbol: "gear")
                    }
                }
            }
            .navigationTitle("Tweaks")
        }
    }
}

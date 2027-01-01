//
//  LiquidGlassView.swift
//  Erosion
//
//  Created by lunginspector on 12/20/26.
//

import SwiftUI

struct LiquidGlassView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var gp = GPStore.shared
    
    var body: some View {
        List {
            if vrs.majorVersion == 26 || vrs.majorVersion == 19 {
                Section {
                    LiquidGlassPreview(lgDisabled: gp.keyBinding([GPKey.lgDisable]), lgFallback: gp.keyBinding([GPKey.lgFallback]))
                        .listRowInsets(EdgeInsets())
                    if vrs.minorVersion == 0 { Toggle("Disable Liquid Glass", isOn: gp.keyBinding([GPKey.lgDisable])).disabled(gp.boolVal(GPKey.lgFallback)) }
                    Toggle("Liquid Glass Fallback", isOn: gp.keyBinding([GPKey.lgFallback])).disabled(gp.boolVal(GPKey.lgDisable))
                }
            }
            
            Section {
                if vrs.majorVersion == 26 || vrs.majorVersion == 19 {
                    Toggle("Disable Specular Motion", isOn: gp.keyBinding([GPKey.lgSpecMot]))
                    Toggle("Disable Outer Refraction", isOn: gp.keyBinding([GPKey.lgOutRefr]))
                }
                Toggle("Disable HDR", isOn: gp.keyBinding([GPKey.lgHDR], shouldInvert: true))
            } header: {
                HeaderLabel("Glass Appearance", symbol: "square.on.square.intersection.dashed")
            }
            .disabled(gp.boolVal(GPKey.lgDisable) || gp.boolVal(GPKey.lgFallback))
            
            Section {
                Toggle("Disable Clock Glass", isOn: gp.keyBinding([GPKey.lgClock]))
                Toggle("Disable Dock Glass", isOn: gp.keyBinding([GPKey.lgDock]))
                Toggle("Disable Glassy LS Buttons", isOn: gp.keyBinding([GPKey.glassButtons]))
                Toggle("Force Glass on Apps", isOn: gp.keyBinding([GPKey.lgIgnoreAppBuild]))
            } header: {
                HeaderLabel("Global Interface", symbol: "globe")
            }
            .disabled(gp.boolVal(GPKey.lgDisable) || gp.boolVal(GPKey.lgFallback))
        }
        .navigationTitle("Liquid Glass")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    Alertinator.shared.alert(title: AppMsg.confirmRevert + " This will also reset your preferences tweaks.", actionLabel: "Revert", action: {
                        do {
                            try gp.revert()
                            Alertinator.shared.alert(title: AppMsg.revertHeader, body: AppMsg.respring, actionLabel: "Respring", action: { respring() })
                        } catch {
                            print("(gp) failed to revert tweaks: \(error)")
                            Alertinator.shared.alert(title: AppMsg.revertFailedHeader, body: AppMsg.applyFailed)
                        }
                    })
                } label: {
                    Label("Revert", systemImage: "gobackward")
                        .labelStyle(.iconOnly)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Apply", role: .adaptiveConfirm) {
                    do {
                        try gp.apply()
                        Alertinator.shared.alert(title: AppMsg.applyHeader, body: AppMsg.respring, actionLabel: "Respring", action: { respring() })
                    } catch {
                        print("(gp) failed to apply tweaks: \(error)")
                        Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
                    }
                }
            }
        }
        .onAppear {
            if gp.currentDict.isEmpty {
                do { try gp.initTweak() } catch {
                    print("(gp) failed to init tweak: \(error)")
                    Alertinator.shared.alert(title: AppMsg.tweakFailedInitHeader, body: AppMsg.tweakFailedInit, showCancel: false, actionLabel: "Cancel", action: { dismiss() })
                }
            }
        }
    }
}

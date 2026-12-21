//
//  SpringBoardView.swift
//  Erosion
//
//  Created by lunginspector on 12/18/26.
//

import SwiftUI

struct PrefsView: View {
    @StateObject private var gp = GPStore.shared
    @EnvironmentObject var mgr: ErosionManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Set Time Format", isOn: gp.dateFormatBinding())
                    if gp.dateFormatBinding().wrappedValue {
                        TextField("h:mm a", text: $gp.timeFormat)
                    }
                } header: {
                    HeaderLabel("Time Format", symbol: "clock")
                }
                
                Section {
                    Toggle("Right-To-Left Layout", isOn: gp.keyBinding([GPKey.rtl]))
                    Toggle("Left-To-Right Layout", isOn: gp.keyBinding([GPKey.ltr]))
                    Toggle("Show Build Number in Status Bar", isOn: gp.keyBinding([GPKey.uiBuildNum]))
                    Toggle("Disable Seconds on Clock Icon", isOn: gp.keyBinding([GPKey.sbClockSec]))
                } header: {
                    HeaderLabel("User Interface", symbol: "iphone")
                }
                
                Section {
                    Toggle("Show Hidden Applications", isOn: gp.keyBinding([GPKey.sbHiddenIcons]))
                    Toggle("Metal HUD Debugging", isOn: gp.keyBinding([GPKey.metalHud]))
                    Toggle("Disable Spolight Website Searching", isOn: gp.keyBinding([GPKey.spotlightWeb]))
                    if vrs.majorVersion >= 18 { Toggle("Show Button Droplets in Screenshots", isOn: gp.keyBinding([GPKey.droplets])) }
                    if doubleSysVrs() == 26.0 || doubleSysVrs() == 19.0 { Toggle("Enable Keyflick Gestures", isOn: gp.keyBinding([GPKey.keyFlick])) }
                } header: {
                    HeaderLabel("System Behavior", symbol: "cpu")
                }

                Section {
                    Toggle("iMessage Debugging", isOn: gp.keyBinding([GPKey.dbgMessages]))
                    Toggle("Continuity Debugging", isOn: gp.keyBinding([GPKey.dbgContinuity]))
                    Toggle("FaceTime Debugging", isOn: gp.keyBinding([GPKey.dbgFaceTime]))
                    Toggle("Enable Accessory Developer", isOn: gp.keyBinding([GPKey.acccessoryDev]))
                } header: {
                    HeaderLabel("Debugging", symbol: "ant")
                }
            }
            .navigationTitle("Preferences")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        do {
                            try gp.revert()
                            Alertinator.shared.alert(title: AppMsg.revertHeader, body: AppMsg.respring, actionLabel: "Respring", action: { respring() })
                        } catch {
                            print("(gp) failed to revert tweaks: \(error)")
                            Alertinator.shared.alert(title: AppMsg.revertFailedHeader, body: AppMsg.applyFailed)
                        }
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
                    }
                }
            }
        }
    }
}


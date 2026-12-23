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
                } footer: {
                    Text("Note that a custom format will not apply to the status bar.")
                }
                
                Section {
                    Toggle("Disable Icon Fly-In", isOn: gp.keyBinding([GPKey.iconFlyIn]))
                    Toggle("Disable Icon Parallax", isOn: gp.keyBinding([GPKey.iconParallax]))
                    Toggle("Disable Seconds on Clock Icon", isOn: gp.keyBinding([GPKey.sbClockSec]))
                    Toggle("Show Hidden Applications", isOn: gp.keyBinding([GPKey.sbHiddenIcons]))
                } header: {
                    HeaderLabel("Home Screen", symbol: "house")
                }
                
                Section {
                    Toggle("Disable Notifications", isOn: gp.keyBinding([GPKey.notifs]))
                    Toggle("Show Authentication Line", isOn: gp.keyBinding([GPKey.authLine]))
                    Toggle("Right-To-Left Layout", isOn: gp.keyBinding([GPKey.rtl]))
                    Toggle("Left-To-Right Layout", isOn: gp.keyBinding([GPKey.ltr]))
                } header: {
                    HeaderLabel("Lock Screen & Layout", symbol: "lock.iphone")
                }
                
                Section {
                    Toggle("Show Build Number in Status Bar", isOn: gp.keyBinding([GPKey.uiBuildNum]))
                    Toggle("Show Wi-Fi RSRP", isOn: gp.keyBinding([GPKey.rsrp]))
                    Toggle("Hide Breadcrumbs", isOn: gp.keyBinding([GPKey.breadcrumb]))
                    Toggle("Hide Dynamic Island", isOn: gp.keyBinding([GPKey.islandDisable]))
                    Toggle("Show Recording Overrides", isOn: gp.keyBinding([GPKey.overrides]))
                } header: {
                    HeaderLabel("Status Bar", symbol: "wifi")
                }
                
                Section {
                    Toggle("Show Button Droplets in Screenshots", isOn: gp.keyBinding([GPKey.droplets]))
                    Toggle("Metal HUD Debugging", isOn: gp.keyBinding([GPKey.metalHud]))
                    if doubleSysVrs() == 26.0 || doubleSysVrs() == 19.0 { Toggle("Enable Keyflick Gestures", isOn: gp.keyBinding([GPKey.keyFlick])) }
                } header: {
                    HeaderLabel("Overlays", symbol: "square.on.square.intersection.dashed")
                }
                
                Section {
                    Toggle("Disable Auto-Dim", isOn: gp.keyBinding([GPKey.autoDim]))
                    Toggle("Disable Auto-Dim on AC", isOn: gp.keyBinding([GPKey.autoDimAC]))
                    Toggle("Don't Lock after Respring", isOn: gp.keyBinding([GPKey.autoLockRespring]))
                    Toggle("Disable Locking Permanently", isOn: gp.keyBinding([GPKey.dontLockEver]))
                } header: {
                    HeaderLabel("Locking Behavior", symbol: "lock")
                }
                
                Section {
                    Toggle("Disable LPM Alerts", isOn: gp.keyBinding([GPKey.lpAlerts]))
                    Toggle("Action Button behaves as Camera Control", isOn: gp.keyBinding([GPKey.actionButtonCapture]))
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
                        Alertinator.shared.alert(title: AppMsg.confirmRevert, actionLabel: "Revert", action: {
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
}


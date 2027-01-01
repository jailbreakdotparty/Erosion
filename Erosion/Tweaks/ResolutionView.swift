//
//  ResolutionView.swift
//  Erosion
//
//  Created by lunginspector on 12/21/26.
//

import SwiftUI

struct ResolutionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var rs = ResHandler.shared
    @AppStorage("rsApplyWarnShown") var rsApplyWarnShown = false
    
    var body: some View {
        VStack {
            HStack {
                VStack {
                    Text("Height").font(.callout).frame(maxWidth: .infinity, alignment: .leading)
                    TextField("Height", value: $rs.height, format: .number.grouping(.never))
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.center)
                        .font(.title)
                        .disabled(!rs.customResSet)
                }
                VStack {
                    Text("Width").font(.callout).frame(maxWidth: .infinity, alignment: .leading)
                    TextField("Width", value: $rs.width, format: .number.grouping(.never))
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.center)
                        .font(.title)
                        .disabled(!rs.customResSet)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            List {
                if !rs.customResSet {
                    Section {
                        ForEach(ResOptions.iphone) { option in
                            Button {
                                rs.chosenRes = option
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(option.name)
                                        Text(String(option.height) + " x " + String(option.width)).font(.subheadline).foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if rs.chosenRes.id == option.id {
                                        Image(systemName: "checkmark").foregroundStyle(.accent)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .foregroundStyle(Color(.label))
                            }
                        }
                    } header: {
                        HeaderLabel("Presets", symbol: "iphone")
                    }
                }
                
                Section {
                    Toggle("Custom Resolution", isOn: $rs.customResSet)
                } footer: {
                    Text(RSMsg.customResWarn)
                }
            }
            .adaptiveListMargin()
        }
        .navigationTitle("Resolution")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    Alertinator.shared.alert(title: AppMsg.confirmRevert, actionLabel: "Revert", action: {
                        do {
                            try rs.revert()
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
                    if !rsApplyWarnShown {
                        Alertinator.shared.alert(title: "Before you begin...", body: RSMsg.applyWarn, showCancel: false, actionLabel: "I understand.", action: { doApply() })
                    } else {
                        doApply()
                    }
                    @MainActor
                    func doApply() {
                        do {
                            try rs.apply()
                            Alertinator.shared.alert(title: AppMsg.applyHeader, body: AppMsg.respringButMaybeReboot, actionLabel: "Respring", action: { respring() })
                        } catch {
                            print("(gp) failed to apply tweaks: \(error)")
                            Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
                        }
                    }
                }
            }
        }
        .onAppear {
            let res = rs.initTweak()
            if !res {
                Alertinator.shared.alert(title: AppMsg.tweakFailedInitHeader, body: AppMsg.tweakFailedInit, showCancel: false, actionLabel: "Cancel", action: { dismiss() })
            }
        }
    }
}

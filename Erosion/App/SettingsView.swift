//
//  SettingsView.swift
//  Erosion
//
//  Created by lunginspector on 8/20/26.
//

import SwiftUI

struct InodeOption: Identifiable, Hashable {
    var id: String { String(value) }
    var label: String
    var value: Int
}

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var mgr: ErosionManager
    @ObservedObject var updateChecker = UpdateChecker.shared
    @AppStorage("autoUpdateChecker") var autoUpdateChecker = false
    @AppStorage("autoRespring") var autoRespring = false
    
    @State private var selection: Double = 0
    @State private var leakedPaths = [String]()
    
    private let inodeOptions: [InodeOption] = [
        InodeOption(label: "Low", value: 100000),
        InodeOption(label: "Medium", value: 2500000),
        InodeOption(label: "High", value: 5000000),
        InodeOption(label: "Default", value: 7500000),
        InodeOption(label: "Extreme", value: 10000000)
    ]
    
    @State private var inode: Int = 100000
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("PosterBoard", text: $mgr.pbContainerHash)
                        .disabled(mgr.isFetching)
                    TextField("Phone", text: $mgr.mpContainerHash)
                        .disabled(mgr.isFetching)
                    HStack {
                        Button {
                            DispatchQueue.global(qos: .userInitiated).async {
                                mgr.isFetching = true
                                let _ = mgr.fetchContainerHashes(withInode: inode)
                                mgr.isFetching = false
                            }
                        } label: {
                            HStack {
                                if mgr.isFetching {
                                    ProgressView().offset(y: -0.5)
                                }
                                Text(mgr.isFetching ? "Fetching..." : "Fetch")
                            }
                        }
                        .disabled(mgr.isFetching)
                        .buttonStyle(.plain)
                        .foregroundStyle(mgr.isFetching ? .secondary : Color.accentColor)
                        Spacer()
                        Picker("Max Inode", selection: $inode) {
                            ForEach(inodeOptions) { option in
                                Text(option.label).tag(option.value)
                            }
                        }
                        .disabled(mgr.isFetching)
                        .labelsHidden()
                        .padding(.vertical, -6)
                    }
                } header: {
                    HeaderLabel("Container Hashes", symbol: "shippingbox")
                } footer: {
                    Text("If hashes do not appear, it may help to adjust the fetching intensity. Higher options will take longer.")
                }
                
                Section {
                    Toggle("Automatic Update Checker", isOn: $autoUpdateChecker)
                    Toggle("Auto-Respring", isOn: $autoRespring)
                } header: {
                    HeaderLabel("App Settings", symbol: "gearshape")
                } footer: {
                    Text("Automatically resprings your device after applying a tweak.")
                }
                
                if let update = updateChecker.availableUpdate {
                    UpdateAvailableSection(update: update)
                }
                
                Section {
                    AppInfoCell(build: build)
                    NavigationLink("Acknowledgements", destination: AcknowledgementsView())
                    Button(UpdateChecker.shared.status.buttonText) {
                        Task(priority: .userInitiated) {
                            await UpdateChecker.shared.getLatestUpdate(force: true)
                        }
                    }
                    .disabled(UpdateChecker.shared.status == .failed || UpdateChecker.shared.status == .upToDate)
                } header: {
                    HeaderLabel("About", symbol: "info.circle")
                } footer: {
                    Text("Made with love by the [jailbreak.party](https://jailbreak.party) team.\nJoin our [Discord!](https://jailbreak.party/discord)")
                }
                
                Section {
                    LinkCreditCell(image: Image("lunginspector"), name: "lunginspector", description: "Primary developer, tweaks, UI, and file browser.", url: "https://github.com/lunginspector")
                    LinkCreditCell(image: Image("skadz108"), name: "Skadz", description: "Project maintainer and developer, various fixes and backend work.", url: "https://github.com/skadz108")
                    LinkCreditCell(image: Image("forcequit"), name: "forcequit", description: "worse_query sandbox escape and container enumeration strategy.", url: "https://github.com/forcequitOS")
                    LinkCreditCell(image: Image("0xjohnny"), name: "0xjohnny", description: "worse_query sandbox escape.", url: "https://github.com/0xjohnnydev")
                    LinkCreditCell(image: Image("rooootdev"), name: "rooootdev", description: "Various backend components.", url: "https://github.com/rooootdev")
                    LinkCreditCell(image: Image("neonmodder123"), name: "neonmodder123", description: "Developed WebView respring method.", url: "https://github.com/neonmodder123")
                } header: {
                    HeaderLabel("Credits", symbol: "star")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        ToolbarLabel("Close", symbol: "xmark")
                    }
                }
            }
        }
    }
}

struct AcknowledgementsView: View {
    var body: some View {
        List {
            NavigationLink("worse_query") {
                AckDetailView(label: "worse_query", fileName: "worse_query_LICENSE")
            }
            NavigationLink("PrivateKits") {
                AckDetailView(label: "PrivateKits", fileName: "PrivateKits_LICENSE")
            }
        }
        .navigationTitle("Acknowledgements")
        .navigationBarTitleDisplayMode(.inline)
        .adaptiveListMargin()
    }
    
    private struct AckDetailView: View {
        var label: String
        var fileName: String
        
        var body: some View {
            ScrollView {
                VStack {
                    Text(loadLicense(fileName) ?? "")
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 14))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(label)
        }
        
        func loadLicense(_ fileName: String) -> String? {
            if let licenseTxt = try? String(contentsOf: Bundle.main.url(forResource: fileName, withExtension: "txt") ?? URL(fileURLWithPath: "/"), encoding: .utf8) {
                return licenseTxt
            }
            return nil
        }
    }
}

#Preview {
    SettingsView()
}

//
//  ErosionApp.swift
//  Erosion
//
//  Created by lunginspector on 8/14/26.
//

import SwiftUI
import Combine
import UniformTypeIdentifiers

let device = UIDevice.current
let fm = FileManager.default
var pipe = Pipe()
var sema = DispatchSemaphore(value: 0)

@main
struct ErosionApp: App {
    @StateObject private var mgr = ErosionManager.shared
    @State private var currentTab = 0
    @Environment(\.openURL) var openURL
    
    @AppStorage("ogMachineName") var ogMachineName = ""
    @AppStorage("firstLaunch") var firstLaunch = true
    
    init() {
        setvbuf(stdout, nil, _IONBF, 0)
        dup2(pipe.fileHandleForWriting.fileDescriptor, STDOUT_FILENO)
        
        // fix file picker
        let fixMethod = class_getInstanceMethod(UIDocumentPickerViewController.self, #selector(UIDocumentPickerViewController.fix_init(forOpeningContentTypes:asCopy:)))!
        let origMethod = class_getInstanceMethod(UIDocumentPickerViewController.self, #selector(UIDocumentPickerViewController.init(forOpeningContentTypes:asCopy:)))!
        method_exchangeImplementations(origMethod, fixMethod)
    }
    
    @State private var columnVis: NavigationSplitViewVisibility = .all
    @State private var preferredCompCol: NavigationSplitViewColumn = .detail
    
    var body: some Scene {
        WindowGroup {
            Group {
                if UIDevice.current.userInterfaceIdiom == .pad {
                    NavigationSplitView(columnVisibility: $columnVis, preferredCompactColumn: $preferredCompCol) {
                        ContentView()
                            .scrollContentBackground(.hidden)
                            .background(Color(.secondarySystemBackground).opacity(0.1))
                            .navigationSplitViewColumnWidth(385)
                    } detail: {
                        TabView(selection: $currentTab) {
                            TweaksView()
                                .tabItem {
                                    Label("Tweaks", systemImage: "wrench.and.screwdriver")
                                }
                                .id(0)
                            FMRootView()
                                .tabItem {
                                    Label("File Browser", systemImage: "folder")
                                }
                                .id(1)
                        }
                        .toolbar(.hidden)
                    }
                } else {
                    TabView {
                        ContentView()
                            .tabItem {
                                Label("Home", systemImage: "house")
                            }
                            .id(0)
                        TweaksView()
                            .tabItem {
                                Label("Tweaks", systemImage: "wrench.and.screwdriver")
                            }
                            .id(1)
                        FMRootView()
                            .tabItem {
                                Label("File Browser", systemImage: "folder")
                            }
                            .id(2)
                    }
                }
            }
            .environmentObject(mgr)
            .onAppear {
                // setup logging + print app entry logs
                pipe.fileHandleForReading.readabilityHandler = { fh in
                    let data = fh.availableData
                    
                    if data.isEmpty {
                        fh.readabilityHandler = nil
                        sema.signal()
                        return
                    }
                    
                    guard let text = String(data: data, encoding: .utf8) else {
                        return
                    }
                    
                    DispatchQueue.main.async {
                        mgr.logOutput.append(text)
                    }
                }
                print("")
                print("[*] Erosion v\(AppInfo.appVersion) (\(build))")
                print("[*] Running on \(UIDevice.current.systemName) \(UIDevice.current.systemVersion), \(machineName())")
                if !isSupported() && !AppInfo.isDebug {
                    Alertinator.shared.alert(title: "Your \(device.systemName) version is not supported!", body: AppMsg.unsupported, showCancel: false, actionLabel: "Exit", action: { exitinator() })
                    return
                }
                if ogMachineName.isEmpty {
                    ogMachineName = machineName()
                }
                // idiot chekcer
                if wqSupported() {
                    group = wq.getAppGroup()
                    if group == "group.com.jbdotparty.Erosion.WQ" && !AppInfo.isDebug && firstLaunch {
                        // Idiot checker - Skadz 2026-11-09
                        Alertinator.shared.alert(title: "Using default App Group!", body: AppMsg.idiot, showCancel: false, actionLabel: AppMsg.understandWillStayQuiet, action: { })
                    }
                    print("(wq) Using app group: \(group)")
                }
                // blobswap granting
                if let bookmark = UserDefaults.standard.value(forKey: "carrierBM") as? Data {
                    bs_set_carrier(bookmark)
                    grantAccess()
                } else {
                    let folderURL = URL.documentsDirectory.appendingPathComponent(".CarrierMarker_DoNotDelete")
                    try? fm.createDirectory(at: folderURL, withIntermediateDirectories: true)
                    
                    let res = bs.setCarrier(folderURL)
                    if res {
                        grantAccess()
                    } else {
                        Alertinator.shared.alert(title: "Failed to set carrier!", body: AppMsg.superIdiot, showCancel: false, actionLabel: AppMsg.understandWillStayQuiet, action: {})
                    }
                }
                @MainActor
                func grantAccess() {
                    let res = bs.grantLaunchAccess()
                    if !res {
                        Alertinator.shared.alert(title: "Failed to grant launch access!", body: AppMsg.superIdiot, showCancel: false, actionLabel: AppMsg.understandWillStayQuiet, action: {})
                    }
                }
                if mgr.pbContainerHash.isEmpty || mgr.mpContainerHash.isEmpty {
                    let dirs = fsHandlers.getDirPathsFM(FSPaths.appContainers)
                    mgr.pbContainerHash = fsHandlers.getContainerPath(dirs, forMatch: SysBID.poster, hashOnly: true) ?? ""
                    mgr.mpContainerHash = fsHandlers.getContainerPath(dirs, forMatch: SysBID.phone, hashOnly: true) ?? ""
                }
                if firstLaunch {
                    try? fm.createDirectoryIfNeeded(at: AppURL.backups)
                }
                firstLaunch = false
            }
            .task(priority: .background) {
                await UpdateChecker.shared.getLatestUpdate()
                
                if let update = UpdateChecker.shared.availableUpdate {
                    Alertinator.shared.alert(title: "Update Available!", body: "A newer release of Erosion (\(update.name)) is available! Would you like to open the release page?", actionLabel: "Open", action: {
                        openURL(update.url)
                    })
                }
            }
            .overlay {
                if mgr.shouldRespring {
                    RespringView()
                        .brightness(-1.0)
                        .ignoresSafeArea()
                }
            }
        }
    }
}

extension UIDocumentPickerViewController {
    @objc func fix_init(forOpeningContentTypes contentTypes: [UTType], asCopy: Bool) -> UIDocumentPickerViewController {
        return fix_init(forOpeningContentTypes: contentTypes, asCopy: true)
    }
}

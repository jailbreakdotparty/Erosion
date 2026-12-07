//
//  FMRootView.swift
//  Erosion
//
//  Created by lunginspector on 8/26/26.
//

import SwiftUI

enum FSPaths {
    static let appContainers = "/var/mobile/Containers/Data/Application"
    static var appBundles = "/var/containers/Bundle/Application"
}

enum FSURL {
    static let appContainers = URL(fileURLWithPath: FSPaths.appContainers)
    static var sysGroup = URL(fileURLWithPath: "/var/containers/Shared/SystemGroup")
    static var configProfiles = FSURL.sysGroup.appendingPathComponent("systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles")
    static var internalDaemons = URL(fileURLWithPath: "/var/mobile/Containers/Data/InternalDaemon")
    static var appPlugins = URL(fileURLWithPath: "/var/mobile/Containers/Data/PluginKitPlugin")
    static var appGroup = URL(fileURLWithPath: "/var/mobile/Containers/Shared/AppGroup")
    static var systemData = URL(fileURLWithPath: "/var/containers/Data/System")
}

struct FMRootView: View {
    @State private var showSettingsSheet = false
    @State private var showFavs = false
    @EnvironmentObject var mgr: ErosionManager
    
    var body: some View {
        NavigationStack(path: $mgr.fmNavPath) {
            List {
                Section {
                    Button {
                        mgr.fmNavPath.append(FMNavObj(url: FSURL.appContainers, isContainer: true, shouldGrant: false))
                    } label: {
                        NavigationLabel(text: "Data Containers")
                    }
                    Button {
                        mgr.fmNavPath.append(FMNavObj(url: FSURL.appPlugins, isContainer: true, shouldGrant: false))
                    } label: {
                        NavigationLabel(text: "Plugin Containers")
                    }
                    if raveSupported() || AppInfo.isDebug {
                        Button {
                            mgr.fmNavPath.append(FMNavObj(url: FSURL.appGroup, isContainer: true, shouldGrant: false))
                        } label: {
                            NavigationLabel(text: "App Groups")
                        }
                    }
                } header: {
                    HeaderLabel("Apps", symbol: "square.grid.2x2")
                }
                
                Section {
                    Button {
                        mgr.fmNavPath.append(FMNavObj(url: FSURL.internalDaemons, isContainer: true, shouldGrant: false))
                    } label: {
                        NavigationLabel(text: "Daemon Containers")
                    }
                    if raveSupported() || AppInfo.isDebug {
                        Button {
                            mgr.fmNavPath.append(FMNavObj(url: FSURL.systemData, isContainer: false, shouldGrant: true))
                        } label: {
                            NavigationLabel(text: "System Containers")
                        }
                        Button {
                            mgr.fmNavPath.append(FMNavObj(url: FSURL.sysGroup, isContainer: true, shouldGrant: false))
                        } label: {
                            NavigationLabel(text: "SystemGroup Containers")
                        }
                    }
                } header: {
                    HeaderLabel("System", symbol: "gear")
                }
            }
            .navigationTitle("File Browser")
            .navigationDestination(for: FMNavObj.self) { object in
                FileBrowserView(path: object.url, isContainer: object.isContainer, shouldGrant: object.shouldGrant)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettingsSheet = true
                    } label: {
                        Label("Settings", systemImage: "gear").labelStyle(.iconOnly)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showFavs.toggle()
                        } label: {
                            Label("Favorites", systemImage: "star")
                        }
                        
                        Button {
                            Alertinator.shared.prompt(title: "Where would you like to go?", text: "", completion: { path in
                                let path = generateNavPath(path: path ?? "")
                                
                                mgr.fmNavPath.append(FMNavObj(url: URL(fileURLWithPath: path), isContainer: false, shouldGrant: true))
                            })
                        } label: {
                            Label("Go to Directory...", systemImage: "arrow.right.arrow.left")
                        }
                    } label: {
                        Label("Options", systemImage: "ellipsis").labelStyle(.iconOnly)
                    }
                }
            }
            .sheet(isPresented: $showSettingsSheet) {
                FMSettings()
            }
            .sheet(isPresented: $showFavs) {
                FavoritesSheet()
            }
        }
    }
}

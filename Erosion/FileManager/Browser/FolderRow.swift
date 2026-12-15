//
//  FolderRow.swift
//  AccessiblePlus
//
//  Created by lunginspector on 5/20/26.
//

import SwiftUI

import QuickLook

struct FolderRow: View {
    @EnvironmentObject var mgr: ErosionManager
    var file: FileItem
    var shouldGrant: Bool
    var isContainer: Bool
    
    @State private var previewURL: URL?
    
    @State private var showInfo = false
    
    var body: some View {
        Button {
            mgr.fmNavPath.append(FMNavObj(url: file.destURL, isContainer: false, shouldGrant: isSysGroupRoot() ? true : false))
        } label: {
            HStack(spacing: isSolariumUI() ? 12 : 10) {
                Group {
                    Image(systemName: "folder")
                        .frame(width: 20, alignment: .center)
                        .foregroundStyle(file.hidden ? .secondary : .primary)
                    Text(file.name)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(file.hidden ? .secondary : .primary)
                }
                
                Spacer()
                
                Button {
                    showInfo.toggle()
                } label: {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.plain)
                .foregroundStyle(file.hidden ? .secondary : .primary)
                Chevron()
            }
        }
        .foregroundStyle(Color(.label))
        .sheet(isPresented: $showInfo) {
            InfoViewer(file)
        }
        .quickLookPreview($previewURL)
        .contextMenu {
            if !isContainer {
                Button {
                    previewURL = file.fileURL
                } label: {
                    Label("Quick Look", systemImage: "eye")
                }
                
                Divider()
                
                Button {
                    showInfo.toggle()
                } label: {
                    Label("Get Info", systemImage: "info.circle")
                }
                
                Button {
                    Alertinator.shared.prompt(title: "What would you like to call this item?", placeholder: file.name, completion: { result in
                        if let name = result {
                            let res = renameItem(file.fileURL, to: name)
                            if res {
                                mgr.refreshFiles.toggle()
                            } else {
                                Alertinator.shared.alert(title: "Failed to rename item!", body: Errors.checkLogs)
                            }
                        }
                    })
                } label: {
                    Label("Rename", systemImage: "pencil")
                }
                
                Button {
                    let res = zipFile(file.fileURL)
                    if res {
                        mgr.refreshFiles.toggle()
                    } else {
                        Alertinator.shared.alert(title: "Failed to compress file!", body: Errors.checkLogs)
                    }
                } label: {
                    Label("Compress", systemImage: "archivebox")
                }
                
                if mgr.isFavorited(file) {
                    Button {
                        mgr.removeFavorite(file)
                    } label: {
                        Label("Unfavorite", systemImage: "star.slash")
                    }
                } else {
                    Button {
                        mgr.addFavorite(file, isContainer: false, shouldGrant: true)
                    } label: {
                        Label("Favorite", systemImage: "star")
                    }
                }
                
                Divider()
                
                Button {
                    if let url = makeTemp(file.fileURL) {
                        presentShareSheet(with: url)
                    }
                } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                
                Button(role: .destructive) {
                    try? fm.removeItem(at: file.fileURL)
                    mgr.refreshFiles.toggle()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            } else {
                if mgr.isFavorited(file) {
                    Button {
                        mgr.removeFavorite(file)
                    } label: {
                        Label("Unfavorite", systemImage: "star.slash")
                    }
                } else {
                    Button {
                        mgr.addFavorite(file, isContainer: false, shouldGrant: true)
                    } label: {
                        Label("Favorite", systemImage: "star")
                    }
                }
            }
        }
    }
    
    func isSysGroupRoot() -> Bool {
        return file.fileURL.path.contains(FSURL.sysGroup.path) && file.fileURL.deletingLastPathComponent().lastPathComponent == "SystemGroup"
    }
}

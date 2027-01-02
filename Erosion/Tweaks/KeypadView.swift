//
//  KeypadView.swift
//  Erosion
//
//  Created by lunginspector on 8/28/26.
//

import SwiftUI
import PhotosUI

struct KeypadView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var kpMgr = KeypadManager.shared
    
    @State private var showSizeAlert = false
    @State private var showFileImporter = false
    @State private var page: Int = 0
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    let columnCount = 3
    let columnSpacing: CGFloat = 10
    
    var body: some View {
        TabView(selection: $page) {
            if librarySupported() {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Enter Passcode")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .font(.system(size: 22))
                        HStack(spacing: 10) {
                            Image(systemName: "circle")
                            Image(systemName: "circle")
                            Image(systemName: "circle")
                            Image(systemName: "circle")
                            Image(systemName: "circle")
                            Image(systemName: "circle")
                        }
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(Color.white)
                    .padding(.bottom, 40)
                    
                    LazyVStack(alignment: .center, spacing: 16) {
                        ForEach(Array(stride(from: 0, to: kpMgr.lsKeypad.count, by: columnCount)), id: \.self) { start in
                            let end = min(start + columnCount, kpMgr.lsKeypad.count)
                            
                            HStack(spacing: columnSpacing) {
                                ForEach($kpMgr.lsKeypad[start..<end]) { $item in
                                    KeyItem(size: $kpMgr.lsSize, kpID: item.kpID, imgData: $item.imgData)
                                        .frame(width: (325 - columnSpacing * CGFloat(columnCount - 1)) / CGFloat(columnCount))
                                        .environmentObject(kpMgr)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(maxWidth: 325)
                    .padding(.bottom, 40)
                    
                    HStack {
                        Picker("Size", selection: $kpMgr.currentSize) {
                            ForEach(KPSize.allCases, id: \.self) { kpSize in
                                Text(kpSize.label + (kpSize == .custom ? " (\(kpMgr.currentCustW)x\(kpMgr.currentCustH))" : "")).tag(kpSize)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .tint(Color.white)
                        .padding(-14)
                        Spacer()
                        Button("Apply") {
                            handleApply()
                        }
                        .padding(.trailing, 4)
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 55)
                }
                .tag(0)
                .onAppear {
                    kpMgr.currentKPOpt = .lockscreen
                }
            }
            
            VStack(spacing: 20) {
                VStack(spacing: 0) {
                    Text("Key Size")
                        .fontWeight(.medium)
                    Picker("Size", selection: $kpMgr.currentSize) {
                        ForEach(KPSize.allCases, id: \.self) { kpSize in
                            Text(kpSize.label + (kpSize == .custom ? " (\(kpMgr.currentCustW)x\(kpMgr.currentCustH))" : "")).tag(kpSize)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .font(.body)
                }
                .font(.system(size: 18))
                .frame(maxWidth: .infinity, alignment: .center)
                LazyVGrid(columns: columns, alignment: .center, spacing: 16) {
                    ForEach($kpMgr.mpKeypad) { $item in
                        KeyItem(size: $kpMgr.mpSize, kpID: item.kpID, imgData: $item.imgData)
                            .environmentObject(kpMgr)
                    }
                }
                .frame(maxWidth: 325)
            }
            .tag(1)
            .onAppear {
                kpMgr.currentKPOpt = .phone
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    handleApply()
                } label: {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(KeypadButtonStyle(isConfirm: true))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 10)
            }
            .padding(.bottom, 30)
        }
        .tabViewStyle(.page)
        .background {
            if librarySupported() {
                Group {
                    if page == 0 {
                        Image(vrs.majorVersion == 27 ? "solarium" : "solarium_26")
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .ignoresSafeArea()
                            .opacity(0.6)
                            .blur(radius: isPad() ? 20 : 0)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: page)
            }
        }
        .navigationTitle("Keypad Themer")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(page == 0 ? .dark : nil)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        kpMgr.maskKeysIntoCircle()
                    } label: {
                        Label("Mask Keys", systemImage: "circle")
                    }
                    Button {
                        kpMgr.currentSize = .defSize
                        kpMgr.getCurrentKeypads()
                    } label: {
                        Label("Get Current Keys", systemImage: "goforward")
                    }
                    Button {
                        openApp(withBID: SysBID.phone)
                    } label: {
                        Label("Open Phone", systemImage: "arrow.up.right.square")
                    }
                    Divider()
                    Button {
                        kpMgr.currentSize = .defSize
                        kpMgr.clearKeypads()
                    } label: {
                        Label("Clear Keys", systemImage: "xmark")
                    }
                    Button(role: .destructive) {
                        handleRevert()
                    } label: {
                        Label("Reset Keys", systemImage: "trash")
                    }
                } label: {
                    Label("Menu", systemImage: "ellipsis")
                        .labelStyle(.iconOnly)
                }
            }
            if #available(iOS 19.0, *) {
                ToolbarSpacer(placement: .topBarTrailing)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Import") {
                    showFileImporter = true
                }
            }
        }
        .onAppear {
            // scuffed level: i don't wanna talk about it.
            if librarySupported() {
                kpMgr.currentKPOpt = .lockscreen
                kpMgr.getCurrentKeypads(saveOgData: true)
                kpMgr.currentKPOpt = .phone
                kpMgr.getCurrentKeypads(saveOgData: true)
                kpMgr.currentKPOpt = .lockscreen
            } else {
                page = 1
                kpMgr.currentKPOpt = .phone
                kpMgr.getCurrentKeypads(saveOgData: true)
            }
        }
        .alert("What would you like the custom size to be?", isPresented: $showSizeAlert) {
            TextField("Width", value: $kpMgr.currentCustW, format: .number)
                .keyboardType(.numberPad)
            TextField("Height", value: $kpMgr.currentCustH, format: .number)
                .keyboardType(.numberPad)
            Button("Cancel", role: .cancel) {
                kpMgr.currentSize = .defSize
            }
            Button("Set") {
                kpMgr.changeSizeOfKeypads()
            }
        }
        .onChange(of: kpMgr.currentSize) { _, newSize in
            if newSize != KPSize.custom {
                kpMgr.changeSizeOfKeypads()
            } else {
                showSizeAlert.toggle()
            }
        }
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.item]) { result in
            handleImport(result)
        }
    }
    
    private func handleApply() {
        let res = kpMgr.applyKeypadItems()
        if res {
            if kpMgr.currentKPOpt == .lockscreen {
                Alertinator.shared.alert(title: AppMsg.applyHeader, body: KPMsg.lsApply)
            } else {
                Alertinator.shared.alert(title: AppMsg.applyHeader, body: KPMsg.mpApply, actionLabel: "Open Phone", action: {
                    openApp(withBID: SysBID.phone)
                })
            }
        } else {
            Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
        }
    }
    
    private func handleRevert() {
        Alertinator.shared.alert(title: AppMsg.confirmRevert, actionLabel: "Revert", action: {
            let res = kpMgr.resetKeypadItems()
            if res {
                kpMgr.clearKeypads()
                kpMgr.getCurrentKeypads()
                if kpMgr.currentKPOpt == .phone {
                    Alertinator.shared.alert(title: AppMsg.revertHeader, body: KPMsg.mpRevert, showCancel: false, actionLabel: "Open Phone", action: {
                        dismiss()
                        openApp(withBID: SysBID.phone)
                    })
                } else {
                    Alertinator.shared.alert(title: AppMsg.revertHeader, showCancel: false, action: {
                        dismiss()
                    })
                }
            } else {
                Alertinator.shared.alert(title: AppMsg.revertFailedHeader, body: AppMsg.applyFailed)
            }
        })
    }
    
    private struct KeyItem: View {
        @EnvironmentObject private var kpMgr: KeypadManager
        @Binding var size: KPSize
        @State var kpID: KeypadID
        @Binding var imgData: Data
        @State private var showPicker = false
        
        var body: some View {
            Button {
                showPicker = true
            } label: {
                if let img = UIImage(data: imgData) {
                    let denoVal: Float = isPad() ? 2.1 : 3.0
                    Image(uiImage: img)
                        .resizable()
                        .frame(width: CGFloat(Float(img.size.width)/denoVal), height: CGFloat(Float(img.size.height)/denoVal))
                        .background {
                            if #available(iOS 19.0, *) {
                                Circle()
                                    .fill(Color.clear)
                                    .glassEffect(.clear, in: .circle)
                                    .frame(width: 78, height: 78)
                            } else {
                                Circle()
                                    .fill(Color(.secondarySystemBackground))
                                    .frame(width: 78, height: 78)
                            }
                        }
                } else {
                    if #available(iOS 19.0, *) {
                        Image(systemName: "plus")
                            .font(.system(size: 24))
                            .frame(width: 78, height: 78)
                            .foregroundStyle(Color(.label))
                            .fontWeight(.medium)
                            .glassEffect(.clear.interactive(), in: .circle)
                    } else {
                        Image(systemName: "plus")
                            .font(.system(size: 24))
                            .frame(width: 78, height: 78)
                            .foregroundStyle(Color(.label))
                            .fontWeight(.medium)
                            .background(Color(.secondarySystemBackground), in: .circle)
                    }
                }
            }
            .frame(width: 80, height: 80)
            .sheet(isPresented: $showPicker) {
                ImagePickerView() { data in
                    imgData = data
                    guard let img = UIImage(data: imgData) else { return }
                    let imgData = {
                        switch size {
                        case .defSize: return kpMgr.resizeAndRet(withData: data, isDefault: true)
                        case .custom: return kpMgr.resizeAndRet(withData: data, customSize: CGSize(width: Int(img.size.width), height: Int(img.size.height)))
                        default: return kpMgr.resizeAndRet(withData: data, newSize: size.float)
                        }
                    }()
                    kpMgr.updateKeypadItem(forID: kpID, withData: imgData, ogData: imgData)
                }
            }
        }
    }
    
    // MARK: handle import
    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let fileURL):
            do {
                let stopAccess = fileURL.startAccessingSecurityScopedResource()
                defer {
                    if stopAccess {
                        fileURL.stopAccessingSecurityScopedResource()
                    }
                }
                let res = kpMgr.importTheme(fromURL: fileURL)
                if !res {
                    throw "failed to import theme!"
                }
            } catch {
                print("(kp) failed to import theme: \(error.localizedDescription)")
                Alertinator.shared.alert(title: "Failed to import file!", body: KPMsg.imprtFailed)
            }
        case .failure(let error):
            print("(kp) failed to import file: \(error.localizedDescription)")
            Alertinator.shared.alert(title: "Failed to import file!", body: KPMsg.imprtFailed)
        }
    }
    
}

// MARK: UI
struct KeypadButtonStyle: ButtonStyle {
    var isConfirm = false
    
    func makeBody(configuration: Configuration) -> some View {
        if #available(iOS 19.0, *) {
            configuration.label
                .font(.system(size: 24))
                .frame(width: 75, height: 75)
                .foregroundStyle(Color(.label))
                .fontWeight(.medium)
                .glassEffect(.clear.tint(isConfirm ? Color.accentColor : Color.clear).interactive(), in: .circle)
        } else {
            configuration.label
                .font(.system(size: 24))
                .frame(width: 75, height: 75)
                .foregroundStyle(Color(.label))
                .fontWeight(.medium)
                .background(isConfirm ? Color.accentColor : Color(.secondarySystemBackground), in: .circle)
        }
    }
}

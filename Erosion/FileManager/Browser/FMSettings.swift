//
//  FMSettings.swift
//  Erosion
//
//  Created by lunginspector on 11/25/26.
//

import SwiftUI

struct FMSettings: View {
    @AppStorage("fmInode") var fmInode = 7500000
    private let inodeOptions: [InodeOption] = [
        InodeOption(label: "Low", value: 100000),
        InodeOption(label: "Medium", value: 2500000),
        InodeOption(label: "High", value: 5000000),
        InodeOption(label: "Extreme", value: 7500000),
        InodeOption(label: "Max", value: 10000000)
    ]
    @AppStorage("fmInodeCustom") private var fmInodeCustom = false
    
    @AppStorage("chosenSort") var chosenSort: FileSortMode = .system
    @AppStorage("filesAscend") var filesAscend = true
    @AppStorage("listStyle") var listStyle = 1
    @AppStorage("hideDates") var hideDates = false
    @AppStorage("textViewerSize") var textViewerSize = 10
    @AppStorage("useMonospaced") var useMonospaced = true
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if wqSupported() {
                    Section {
                        HStack {
                            Text("Inode")
                            if fmInodeCustom {
                                TextField("", value: $fmInode, format: .number)
                                    .multilineTextAlignment(.trailing)
                                    .frame(maxWidth: .infinity)
                            } else {
                                Spacer()
                                Picker("Max Inode", selection: $fmInode) {
                                    ForEach(inodeOptions) { option in
                                        Text(option.label).tag(option.value)
                                    }
                                }
                                .labelsHidden()
                                .padding(.vertical, -6)
                            }
                        }
                        Toggle("Custom Inode", isOn: $fmInodeCustom)
                    } header: {
                        HeaderLabel("Container Fetching", symbol: "externaldrive")
                    } footer: {
                        Text("Higher options usually yield more files. Note that this setting is only relevant to SystemGroup containers.")
                    }
                }
                
                Section {
                    Picker("List Style", selection: $listStyle) {
                        Text("Default").tag(1)
                        Text("Plain").tag(2)
                        Text("Grouped").tag(3)
                    }
                    Toggle("Hide Dates", isOn: $hideDates)
                } header: {
                    HeaderLabel("View Options", symbol: "eye")
                }
                
                Section {
                    Stepper(value: $textViewerSize) {
                        HStack {
                            Text("Text Size")
                            Spacer()
                            Text(textViewerSize.description)
                        }
                    }
                    Toggle("Monospaced Font", isOn: $useMonospaced)
                } header: {
                    HeaderLabel("Text Viewer", symbol: "doc.plaintext")
                }
            }
            .navigationTitle("Browser Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Close", systemImage: "xmark").labelStyle(.iconOnly)
                    }
                }
            }
        }
    }
}

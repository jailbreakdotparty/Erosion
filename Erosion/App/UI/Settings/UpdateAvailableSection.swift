//
//  UpdateAvailableSection.swift
//  Erosion
//
//  Created by Skadz on 12/11/26.
//

import SwiftUI

struct UpdateAvailableSection: View {
    let update: AvailableUpdate
    @Environment(\.openURL) var openURL
    
    var body: some View {
        Section {
            HStack(spacing: 14) {
                VStack(alignment: .leading) {
                    Text(update.name)
                        .font(.title2.weight(.semibold))
                    Text(update.description)
                        .foregroundStyle(.secondary)
                        .font(.callout)
                    
                    Button {
                        openURL(update.url)
                    } label: {
                        ButtonLabel("Update", symbol: "arrow.up.forward")
                    }
                    .buttonStyle(RectangleButtonStyle(color: .blue))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } header: {
            HeaderLabel("Update Available!", symbol: "arrow.down.circle")
        }
    }
}

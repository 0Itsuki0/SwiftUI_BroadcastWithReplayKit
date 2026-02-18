//
//  BroadcastPickerView.swift
//  BroadcastWithReplayKit
//
//  Created by Itsuki on 2026/02/18.
//

import ReplayKit
import SwiftUI

struct BroadcastPickerView: UIViewRepresentable {
    let size: CGSize
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let broadcastPicker = RPSystemBroadcastPickerView(
            frame: .init(origin: .zero, size: size)
        )
        // broadcastPicker.preferredExtension = "com.your-app.broadcast.extension"
        broadcastPicker.showsMicrophoneButton = true
        return broadcastPicker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {
    }
}

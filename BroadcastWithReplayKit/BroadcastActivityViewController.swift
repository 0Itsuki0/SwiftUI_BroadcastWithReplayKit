//
//  BroadcastActivityViewController.swift
//  BroadcastWithReplayKit
//
//  Created by Itsuki on 2026/02/18.
//

import ReplayKit
import SwiftUI

struct BroadcastActivityViewController: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss

    var broadcastActivityViewController: RPBroadcastActivityViewController
    @Binding var broadcastController: RPBroadcastController?
    @Binding var error: Error?
    @Binding var serviceInfo: [String: any NSCoding & NSObjectProtocol]
    @Binding var broadcastURL: URL?

    func makeUIViewController(context: Context)
        -> RPBroadcastActivityViewController
    {
        broadcastActivityViewController.delegate = context.coordinator
        return broadcastActivityViewController
    }

    func updateUIViewController(
        _ uiViewController: RPBroadcastActivityViewController,
        context: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    class Coordinator: NSObject, RPBroadcastActivityViewControllerDelegate, RPBroadcastControllerDelegate {
        var parent: BroadcastActivityViewController
        init(_ parent: BroadcastActivityViewController) {
            self.parent = parent
        }

        // MARK: - RPBroadcastActivityViewControllerDelegate
        func broadcastActivityViewController(
            _ broadcastActivityViewController:
                RPBroadcastActivityViewController,
            didFinishWith broadcastController: RPBroadcastController?,
            error: (any Error)?
        ) {
            Task { @MainActor [weak self] in
                guard let self else { return }
                broadcastController?.delegate = self
                self.parent.broadcastController = broadcastController
                self.parent.error = error
                self.parent.dismiss()
            }
        }
        
        // MARK: - RPBroadcastControllerDelegate
        func broadcastController(_ broadcastController: RPBroadcastController, didUpdateBroadcast broadcastURL: URL) {
            Task { @MainActor [weak self] in
                self?.parent.broadcastURL = broadcastURL
            }
        }
        
        func broadcastController(_ broadcastController: RPBroadcastController, didFinishWithError error: (any Error)?) {
            Task { @MainActor [weak self] in
                self?.parent.error = error
                self?.parent.broadcastController = nil
            }
        }
        
        func broadcastController(_ broadcastController: RPBroadcastController, didUpdateServiceInfo serviceInfo: [String : any NSCoding & NSObjectProtocol]) {
            Task { @MainActor [weak self] in
                self?.parent.serviceInfo = serviceInfo
            }
        }
    }
}

//
//  ContentView.swift
//  BroadcastWithReplayKit
//
//  Created by Itsuki on 2026/02/15.
//

import Combine
import ReplayKit
import SwiftUI

struct ContentView: View {
    @State private var broadcastActivityViewController:
        RPBroadcastActivityViewController?
    @State private var broadcastController: RPBroadcastController?
    @State private var error: Error?

    @State private var showBroadcastActivityViewController = false
    @State private var isBroadcasting = false
    @State private var isPaused = false
    @State private var serviceInfo: [String: any NSCoding & NSObjectProtocol] =
        [:]
    @State private var broadcastURL: URL? = nil

    @State private var cancellable: Cancellable?

    private let buttonSize: CGSize = .init(width: 48, height: 48)

    var body: some View {
        VStack(spacing: 24) {
            Text("Simple")
                .font(.title2)
                .fontWeight(.semibold)
            Text("No Fine Control (Just Start & Stop)")
                .foregroundStyle(.secondary)
                .font(.caption)
            Text("with `RPSystemBroadcastPickerView`")
                .foregroundStyle(.secondary)
                .font(.caption)
            BroadcastPickerView(size: self.buttonSize)
                .frame(
                    width: self.buttonSize.width,
                    height: self.buttonSize.height
                )

            Divider()

            Text("A Little More Control")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Start/Stop, Pause/Resume, URL, Service Info.")
                .foregroundStyle(.secondary)
                .font(.caption)

            Text(
                "with `RPBroadcastActivityViewController` + `RPBroadcastController`"
            )
            .foregroundStyle(.secondary)
            .font(.caption)

            if let error {
                Text(error.localizedDescription)
                    .foregroundStyle(.red)
            }

            if let broadcastController, isBroadcasting {
                if let broadcastURL {
                    Text("Broadcast URL: \(broadcastURL.absoluteString)")
                }
                ForEach(Array(serviceInfo.keys), id: \.self) { key in
                    if let value = serviceInfo[key] {
                        Text(String("\(key): \(value)"))
                    }
                }

                Button(
                    action: {
                        self.isPaused
                            ? broadcastController.resumeBroadcast()
                            : broadcastController.pauseBroadcast()
                        self.isPaused = !self.isPaused
                    },
                    label: {
                        Text(isPaused ? "Resume" : "Pause")
                    }
                )

                Button(
                    action: {
                        broadcastController.finishBroadcast(handler: {
                            self.error = $0
                            self.isBroadcasting = false
                            self.isPaused = false
                            self.broadcastController = nil
                        })
                    },
                    label: {
                        Text("Finish Broadcast")
                    }
                )

            } else {
                Button(
                    action: {
                        RPBroadcastActivityViewController.load(
                            withPreferredExtension: nil,
                            handler: { controller, error in
                                self.broadcastActivityViewController =
                                    controller
                                self.error = error
                            }
                        )
                    },
                    label: {
                        Text("Start Broadcast")
                    }
                )
            }

        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.yellow.opacity(0.1))
        .navigationTitle("Broadcast App Screen")
        .onChange(
            of: self.broadcastActivityViewController,
            initial: true,
            {
                if self.broadcastActivityViewController != nil {
                    self.showBroadcastActivityViewController = true
                } else {
                    self.showBroadcastActivityViewController = false
                }
            }
        )
        .sheet(
            isPresented: $showBroadcastActivityViewController,
            onDismiss: {
                self.broadcastActivityViewController = nil
                if let broadcastController {
                    broadcastController.startBroadcast(handler: {
                        self.error = $0
                        self.isBroadcasting = $0 == nil
                    })
                }

            },
            content: {
                if let broadcastActivityViewController {
                    BroadcastActivityViewController(
                        broadcastActivityViewController:
                            broadcastActivityViewController,
                        broadcastController: $broadcastController,
                        error: $error,
                        serviceInfo: $serviceInfo,
                        broadcastURL: $broadcastURL
                    )
                    .ignoresSafeArea()
                    .presentationDetents([.height(240)])
                }
            }
        )
    }
}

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

#Preview {
    NavigationStack {
        ContentView()
    }
}

//
//  BroadcastSetupViewController.swift
//  BroadcastUploadSetupUI
//
//  Created by Itsuki on 2026/02/15.
//

import ReplayKit

class BroadcastSetupViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .yellow.withAlphaComponent(0.1)
        
        let stackView = UIStackView(arrangedSubviews: [makeCancelButton(), makeFinishButton()])
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 24
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)

        // 3. Center in View
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func makeCancelButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("Cancel", for: .normal)
        button.layer.cornerRadius = 5
        button.configuration = .bordered()
        button.configuration?.buttonSize = .medium
        button.addTarget(self, action: #selector(userDidCancelSetup), for: .touchUpInside)
        return button
    }

    private func makeFinishButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("Finish", for: .normal)
        button.layer.cornerRadius = 5
        button.configuration = .borderedProminent()
        button.configuration?.buttonSize = .medium
        button.addTarget(self, action: #selector(userDidFinishSetup), for: .touchUpInside)
        return button
    }
    
    
    // Call this method when the user has finished interacting with the view controller and a broadcast stream can start
    @objc func userDidFinishSetup() {
        // URL of the resource where broadcast can be viewed that will be returned to the application
        let broadcastURL = URL(string:"http://apple.com/broadcast/streamID")
        
        // Dictionary with setup information that will be provided to broadcast extension when broadcast is started
        let setupInfo: [String : NSCoding & NSObjectProtocol] = ["broadcastName": "Itsuki Broadcasting Service" as NSCoding & NSObjectProtocol]
        
        // Tell ReplayKit that the extension is finished setting up and can begin broadcasting
        self.extensionContext?.completeRequest(withBroadcast: broadcastURL!, setupInfo: setupInfo)
    }
    
    @objc func userDidCancelSetup() {
        let error = NSError(domain: "YouAppDomain", code: -1, userInfo: nil)
        // Tell ReplayKit that the extension was cancelled by the user
        self.extensionContext?.cancelRequest(withError: error)
    }
}

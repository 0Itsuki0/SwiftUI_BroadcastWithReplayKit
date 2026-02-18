//
//  SampleHandler.swift
//  BroadcastUpload
//
//  Created by Itsuki on 2026/02/15.
//

import ReplayKit

// For sample implementation on handling Sampler Buffer for an HLS server
// Please refer to my GitHub: https://github.com/0Itsuki0/SwiftUI_HLSStreamingApp
class SampleHandler: RPBroadcastSampleHandler {

    override func broadcastPaused() {
        // User has requested to pause the broadcast. Samples will stop being delivered.
        // for example, to pass some service info to inform the container app
        // self.updateServiceInfo()
    }
    
    override func broadcastResumed() {
        // User has requested to resume the broadcast. Samples delivery will resume.
    }
    
    override func broadcastFinished() {
        // User has requested to finish the broadcast.
    }
    
    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        switch sampleBufferType {
        case RPSampleBufferType.video:
            // Handle video sample buffer
            break
        case RPSampleBufferType.audioApp:
            // Handle audio sample buffer for app audio
            break
        case RPSampleBufferType.audioMic:
            // Handle audio sample buffer for mic audio
            break
        @unknown default:
            // Handle other sample buffer types
            fatalError("Unknown type of sample buffer")
        }
    }
}

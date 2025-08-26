//
//  NitroPatcherGUIforMacApp.swift
//  NitroPatcherGUIforMac
//
//  Created by Tom on 8/25/25.
//

import SwiftUI

@main
struct NitroPatcherGUIforMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView().frame(width: 640, height: 280)
        }
        
        .windowResizability(.contentSize)
    }
}


class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

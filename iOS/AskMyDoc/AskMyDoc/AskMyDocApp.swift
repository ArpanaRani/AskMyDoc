//
//  AskMyDocApp.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//


import SwiftUI
import ComposableArchitecture

@main
struct AskMyDocApp: App {

    static let store = Store(
        initialState: AppFeature.State()
    ) {
        AppFeature()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: AskMyDocApp.store)
        }
    }
}

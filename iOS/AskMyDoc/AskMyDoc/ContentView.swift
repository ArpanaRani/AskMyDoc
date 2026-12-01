//
//  ContentView.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//

import SwiftUI


import ComposableArchitecture


struct ContentView: View {

    let store: StoreOf<AppFeature>

    var body: some View {
        NavigationStack {
     
            VStack(spacing: 0) {

                //  upload section
                DocumentUploadView(
                    store: store.scope(
                        state: \.documentUpload,
                        action: \.documentUpload
                    )
                )

                Divider()

                // Chat section
                ChatView(
                    store: store.scope(
                        state: \.chat,
                        action: \.chat
                    )
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("AskMyDoc")
            .navigationBarTitleDisplayMode(.inline)
        }    }
}


//
//  ChatView.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//



import SwiftUI
import ComposableArchitecture

struct ChatView: View {

    @Bindable var store: StoreOf<ChatFeature>

    var body: some View {

        VStack(spacing: 0) {

            // Chat Header
            HStack {
                Image(systemName: "message.fill")
                    .foregroundStyle(.blue)

                Text("Chat with your document")
                    .font(.headline)

                Spacer()
            }
            .padding()

            Divider()
            ScrollViewReader { proxy in
                
                
                // Conversation Area
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        
                        ForEach(store.messages) { message in
                            if message.role == .user {
                                
                                // User Question
                                HStack {
                                    Spacer(minLength: 50)
                                    
                                    Text(message.content)
                                        .font(.body)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(Color.blue)
                                        .clipShape(
                                            RoundedRectangle(cornerRadius: 16)
                                        )
                                    
                                }
                                
                            } else {
                                
                                // AI Answer
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Label(
                                        "AskMyDoc",
                                        systemImage: "sparkles"
                                    )
                                    .font(.headline)
                                    
                                    Text(message.content)
                                        .textSelection(.enabled)
                                    Button {
                                        store.send(.playPauseTapped(message.content))
                                    } label: {
                                        Image(
                                            systemName: store.currentSpeechText == message.content &&
                                                store.speechState == .speaking
                                                ? "pause.circle.fill"
                                                : "play.circle.fill"
                                        )
                                        .font(.title2)
                                        .foregroundStyle(.blue)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Color.gray.opacity(0.1))
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 12)
                                )
                            }
                            
                        }
                        
                        // Loading Indicator
                        if store.isLoading {
                            HStack(spacing: 8) {
                                ProgressView()
                                
                                Text("Generating answer...")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(12)
                        }
                        
                        // Error Message
                        if let errorMessage = store.errorMessage {
                            
                            Text(errorMessage)
                                .foregroundStyle(.red)
                                .font(.footnote)
                        }
                        Color.clear
                        .frame(height: 1)
                        .id("chatBottom")

                    }
                    .padding()
                }
                .onChange(of: store.messages.count) { _, _ in

                    Task { @MainActor in

                        await Task.yield()

                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo(
                                "chatBottom",
                                anchor: .bottom
                            )
                        }
                    }
                }
            }
            Divider()

            // Message Input Area
            HStack(spacing: 12) {

                TextField(
                    "Ask a question about your PDF...",
                    text: Binding(
                            get: {
                                store.question
                            },
                            set: { newValue in
                                store.send(.binding(.set(\.question, newValue)))
                            }
                ),
                axis: .vertical )
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)

                Button {
                    store.send(.askTapped)
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
                .disabled(store.isLoading)
            }
            .padding()
        }
    }
}

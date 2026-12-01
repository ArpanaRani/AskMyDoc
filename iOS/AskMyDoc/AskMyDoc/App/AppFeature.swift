//
//  AppFeature.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//


import ComposableArchitecture

@Reducer
struct AppFeature {

    @ObservableState
    struct State: Equatable {
        var documentUpload = DocumentUploadFeature.State()
        var chat = ChatFeature.State()
    }

    enum Action {
        case documentUpload(DocumentUploadFeature.Action)
        case chat(ChatFeature.Action)
    }

    var body: some Reducer<State, Action> {
        Scope(
            state: \.documentUpload,
            action: \.documentUpload
        ) {
            DocumentUploadFeature()
        }
        Scope(
            state: \.chat,
            action: \.chat
        ) {
            ChatFeature()
        }
        Reduce { state, action in
            
            switch action {
                
            case let .documentUpload(.uploadResponse(.success(response))):
                state.chat.documentId = response.documentId
                print("Document ID passed to ChatFeature: \(state.chat.documentId ?? "nil")")
                return .none
                
            case .documentUpload:
                return .none
                
            case .chat:
                return .none
            }
        }
    }
}

//
//  ChatFeature.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//

import ComposableArchitecture
import Foundation


enum SpeechState: Equatable {
    case idle
    case speaking
    case paused
}

@Reducer
struct ChatFeature {
    
    @ObservableState
    struct State: Equatable {
        var question = ""
        var submittedQuestion = ""
        var answer = ""
        var isLoading = false
        var errorMessage: String?
        var documentId: String?
        var messages: [ChatMessage] = []
        var speechState: SpeechState = .idle
        var currentSpeechText: String?
        var speechSessionID: UUID?
    }
    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case askTapped
        case askResponse(Result<AskQuestionResponse, Error>)
        case playPauseTapped(String)
        case speechFinished(UUID)
    }
    var body: some Reducer<State, Action> {
        BindingReducer()
        
        Reduce { state, action in
            
            switch action {
                
            case .binding:
                return .none
                
            case .askTapped:
                guard !state.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    state.errorMessage = "Please enter a question."
                    return .none
                }
                guard let documentId = state.documentId else {
                    state.errorMessage = "Please upload a PDF first."
                    return .none
                }
                state.isLoading = true
                state.errorMessage = nil
                
                let question = state.question.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
                
                state.submittedQuestion = question
                // Append user's question to conversation
                state.messages.append(
                    ChatMessage(
                        role: .user,
                        content: question
                    )
                )
                
                state.question = ""
                return .run { send in
                    do {
                        
                        let response =  try await APIClient().askQuestion(question: question, documentId: documentId)
                        await send(.askResponse(.success(response)))
                        
                    }catch{
                        await(send(.askResponse(.failure(error))))
                    }
                    
                }
                
                
            case let .askResponse(result):
                state.isLoading = false
                
                switch result {
                case let .success(response):
                    
                    state.answer = response.answer
                    
                    // Append AI response to conversation
                    state.messages.append(
                        ChatMessage(
                            role: .assistant,
                            content: response.answer
                        )
                    )
                    state.question = ""
                    print(response.answer)
                    
                case let .failure(error):
                    state.errorMessage = "Failed to get answer: \(error.localizedDescription)"
                }
                
                return .none
                
            case let .speechFinished(sessionID):
                
                guard state.speechSessionID == sessionID else {
                    return .none
                }
                
                state.speechState = .idle
                state.currentSpeechText = nil
                state.speechSessionID = nil
                
                return .none
                
                
            case let .playPauseTapped(text):
                
                // The same answer is currently being spoken
                if state.currentSpeechText == text {
                    
                    switch state.speechState {
                        
                    case .speaking:
                        // Pause the current speech
                        state.speechState = .paused
                        
                        return .run { _ in
                            await SpeechManager.shared.pause()
                        }
                        
                    case .paused:
                        // Continue from the paused position
                        state.speechState = .speaking
                        
                        return .run { _ in
                            await SpeechManager.shared.resume()
                        }
                        
                    case .idle:
                        let sessionID = UUID()
                        state.speechSessionID = sessionID
                        state.speechState = .speaking

                        return .run { send in
                            await SpeechManager.shared.speak(text)
                            await send(.speechFinished(sessionID))
                        }
                    }
                    
                } else {
                    let sessionID = UUID()

                    state.currentSpeechText = text
                    state.speechSessionID = sessionID
                    state.speechState = .speaking

                    return .run { send in
                        await SpeechManager.shared.speak(text)
                        await send(.speechFinished(sessionID))
                    }
                }
            }
        }
    }

    
}


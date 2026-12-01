//
//  DocumentUploadFeature.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//

import ComposableArchitecture
import Foundation

@Reducer
struct DocumentUploadFeature {

    @ObservableState
    struct State: Equatable {
        var selectedFileName: String?
        var selectedFileURL: URL?
        var isUploading = false
        var uploadMessage = ""
        var documentId: String?
    }

    enum Action {
        case documentSelected(URL)
        case uploadTapped
        case uploadResponse(Result<UploadDocumentResponse, Error>)
        case uploadFailed(String)
    }

    var body: some Reducer<State, Action> {
        Reduce { state, action in

            switch action {

            case let .documentSelected(url):
                print("Reducer received URL: \(url)")

                state.selectedFileURL = url
                state.selectedFileName = url.lastPathComponent
                state.uploadMessage = "PDF selected successfully."
                return .none

            case .uploadTapped:
                guard let fileURL = state.selectedFileURL else {
                    state.uploadMessage = "Please select a PDF first."
                    return .none
                }

                state.isUploading = true
                state.uploadMessage = "Uploading..."

                return .run { send in
                    do {
                        let data = try await APIClient().uploadDocument(fileURL: fileURL)
                        await send(.uploadResponse(.success(data)))
                    } catch {
                        await send(.uploadResponse(.failure(error)))
                    }
                }

            case let .uploadResponse(result):
                state.isUploading = false

                switch result {
                case let .success(response):
                    state.uploadMessage = "PDF uploaded successfully!"
                    state.documentId = response.documentId
                case let .failure(error):
                    state.uploadMessage = "Upload failed: \(error.localizedDescription)"
                }

                return .none
                
            default:
                return .none
            }
        }
    }
}


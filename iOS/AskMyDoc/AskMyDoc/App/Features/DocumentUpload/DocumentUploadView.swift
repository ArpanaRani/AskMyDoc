//
//  DocumentUploadView.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//

import SwiftUI
import ComposableArchitecture
import UniformTypeIdentifiers

struct DocumentUploadView: View {

    @Bindable var store: StoreOf<DocumentUploadFeature>

    @State private var isFileImporterPresented = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Document card
            HStack(spacing: 12) {

                Image(systemName: "doc.pdf.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 4) {

                    Text("Your Document")
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Text(store.selectedFileName ?? "No PDF selected")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 4)

                Button {
                    isFileImporterPresented = true
                } label: {
                    Text(store.selectedFileName == nil ? "Choose" : "Change")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(14)
            .background(
                Color(.secondarySystemBackground)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))

            // Upload button
            if store.selectedFileName != nil {

                HStack {
                    Spacer()

                    Button {
                        store.send(.uploadTapped)
                    } label: {
                        Label("Upload Document", systemImage: "arrow.up.doc")
                            .font(.subheadline)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
                    .disabled(store.isUploading)
                }
            }

            // Upload progress
            if store.isUploading {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Uploading PDF...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Upload status
            if !store.uploadMessage.isEmpty {
                Text(store.uploadMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .fileImporter(
            isPresented: $isFileImporterPresented,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in

            switch result {

            case let .success(urls):
                print("1. File selection successful")

                if let url = urls.first {
                    print("2. Selected URL: \(url)")

                    let isAccessing = url.startAccessingSecurityScopedResource()
                    print("3. Security access: \(isAccessing)")

                    store.send(.documentSelected(url))

                    print("4. Action sent to TCA")
                } else {
                    print("No file URL received")
                }

            case let .failure(error):
                print("File selection error: \(error)")
            }
        }
    }


}


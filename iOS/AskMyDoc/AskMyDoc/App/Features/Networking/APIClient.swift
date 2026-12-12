//
//  APIClient.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//

import Foundation

struct APIClient {
    
    private let baseURL = "http://127.0.0.1:8001"
    
    
    
    func uploadDocument(fileURL: URL) async throws -> UploadDocumentResponse {
        
        let endpoint = "\(baseURL)/documents/upload"
        
        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }
        
        let boundary = UUID().uuidString
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )
        
        let hasAccess = fileURL.startAccessingSecurityScopedResource()
        defer {
            if hasAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }
        
        let fileData = try Data(contentsOf: fileURL)
        
        var body = Data()
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append(
            "Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n"
                .data(using: .utf8)!
        )
        body.append("Content-Type: application/pdf\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        let (responseData, response) = try await URLSession.shared.data(for: request)
        
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let uploadResponseData = try JSONDecoder().decode(UploadDocumentResponse.self, from: responseData)
        return uploadResponseData
    }
    
    
    func askQuestion(question: String, documentId: String) async throws -> AskQuestionResponse {
        
        guard let url = URL(string: "\(baseURL)/documents/ask") else {
            throw URLError(.badURL)
        }
        
        let requestBody = QuestionRequest(
            question: question,
            documentId: documentId
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        print(String(data: data, encoding: .utf8) ?? "Unable to read response")

        return try JSONDecoder().decode(AskQuestionResponse.self, from: data)
    }
}

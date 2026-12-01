//
//  APIModels.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 30/11/26.
//


import Foundation

struct UploadDocumentResponse: Decodable {
    let documentId: String
    let filename: String
    let totalPages: Int
    let totalChunks: Int
    let message: String

    enum CodingKeys: String, CodingKey {
        case documentId = "document_id"
        case filename
        case totalPages = "total_pages"
        case totalChunks = "total_chunks"
        case message
    }
}
struct QuestionRequest: Encodable {
    let question: String
    let documentId: String

    enum CodingKeys: String, CodingKey {
        case question
        case documentId = "document_id"
    }
}
struct RetrievedChunk: Decodable {
    let text: String
    let pageNumber: Int
    let chunkIndex: Int
    let similarityScore: Double

    enum CodingKeys: String, CodingKey {
        case text
        case pageNumber = "page_number"
        case chunkIndex = "chunk_index"
        case similarityScore = "similarity_score"
    }
}
struct AskQuestionResponse: Decodable {
    let question: String
    let retrievedChunks: [RetrievedChunk]
    let answer: String

    enum CodingKeys: String, CodingKey {
        case question
        case retrievedChunks = "retrieved_chunks"
        case answer
    }
}

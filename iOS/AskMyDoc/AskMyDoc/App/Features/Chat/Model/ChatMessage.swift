//
//  ChatMessage.swift
//  AskMyDoc
//
//  Created by Arpana Rani on 01/12/26.
//

import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id: UUID
    let role: Role
    let content: String

    enum Role {
        case user
        case assistant
    }

    init(
        id: UUID = UUID(),
        role: Role,
        content: String
    ) {
        self.id = id
        self.role = role
        self.content = content
    }
}

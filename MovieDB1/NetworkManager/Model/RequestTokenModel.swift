//
//  RequestTokenModel.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 20.12.2024.
//

import Foundation

struct RequestTokenModel: Codable {
    let success: Bool
    let expiresAt, requestToken: String

    enum CodingKeys: String, CodingKey {
        case success
        case expiresAt = "expires_at"
        case requestToken = "request_token"
    }
}

struct RequestTokenModel2: Codable {

    let requestToken: String

    enum CodingKeys: String, CodingKey {
        case requestToken = "request_token"
    }
}

struct ValidateAuthenticationModel: Encodable {
    let username: String
    let password, requestToken: String

    enum CodingKeys: String, CodingKey {
        case username, password
        case requestToken = "request_token"
    }
    
    func toDictionary() -> [String: Any]{
        return [
            "username" : self.username,
            "password" : self.password,
            "request_token" : self.requestToken,
        ]
    }
}

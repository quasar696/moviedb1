//
//  APIResult.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 20.12.2024.
//

import Foundation

enum APIResult<T> {
    case success(T)
    case failure(NetworkError)
}

enum NetworkError {
    case networkFail
    case incorrectJSON
    case unknown
    case serverError(reason: String)
    case failedWith(reason: String)
}

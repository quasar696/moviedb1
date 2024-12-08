//
//  Genres.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 02.12.2024.
//

import Foundation

struct Genre: Codable {
    let id: Int?
    let name: String?
}

struct GenresEntity: Codable {
    let genres: [Genre]
}

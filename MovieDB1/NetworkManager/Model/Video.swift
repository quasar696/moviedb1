//
//  Video.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 14.12.2024.
//

import Foundation

struct VideoEntity: Decodable {
    let results: [Video]
}

struct Video: Decodable {
    let key: String?
    let site: String?
}

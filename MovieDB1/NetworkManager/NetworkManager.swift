//
//  NetworkManager.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 13.10.2024.
//

import Foundation
import UIKit
import Alamofire

class NetworkManager {
    static var shared = NetworkManager()
    
    private let apikey = "79ce90aeca72e0a7b625321b8324040d"
    private let session = URLSession(configuration: .default)
    private let urlImageString = "https://image.tmdb.org/t/p/w500"

    
    private lazy var urlComponents: URLComponents = {
        var urlComponents = URLComponents()
        urlComponents.scheme = "https"
        urlComponents.host = "api.themoviedb.org"
        urlComponents.queryItems = [URLQueryItem(name: "api_key", value: apikey)]
        
        return urlComponents
    }()
    
    func loadMovie(complition: @escaping (Movie) -> ()) {
        urlComponents.path = "/3/movie/now_playing"
        guard let url = urlComponents.url else {return}
        
        DispatchQueue.global().async {
            let task = self.session.dataTask(with: url) { data, response, error in
                if let error {
                    print(error)
                }
                
                guard let data else {
                    print("Error: Did not receive data")
                    return
                }
                
                guard let response = response as? HTTPURLResponse, (200 ..< 300) ~= response.statusCode else {
                    print("Error: HTTP request failed")
                    return
                }
                
                if let movies = try? JSONDecoder().decode(Movie.self, from: data) {
                    DispatchQueue.main.async {
                        complition(movies)
                    }
                }
               
            }
            task.resume()
        }
    }
    
    func loadMovieDetail(movieID: Int, complition: @escaping (MovieDetail) -> ()) {
        urlComponents.path = "/3/movie/\(movieID)"
        guard let url = urlComponents.url else {return}
        
        DispatchQueue.global().async {
            let task = self.session.dataTask(with: url) { data, response, error in
                if let error {
                    print(error)
                }
                
                guard let data else {
                    print("Error: Did not receive data")
                    return
                }
                
                guard let response = response as? HTTPURLResponse, (200 ..< 300) ~= response.statusCode else {
                    print("Error: HTTP request failed")
                    return
                }
                
                if let movieDetail = try? JSONDecoder().decode(MovieDetail.self, from: data) {
                    DispatchQueue.main.async {
                        complition(movieDetail)
                    }
                }
            }
            task.resume()
        }
    }
    
    func loadGenres(complition: @escaping ([Genre]) -> ()) {
        urlComponents.path = "/3/genre/movie/list"
        guard let requestURL = urlComponents.url else {return}
        DispatchQueue.global().async {
            AF.request(requestURL).responseJSON { response in
                guard let data = response.data  else {
                    print("Error: Did not receive data")
                    return
                }
                
                if let genresEntity = try? JSONDecoder().decode(GenresEntity.self, from: data) {
                    DispatchQueue.main.async {
                        complition(genresEntity.genres)
                    }
                }
            }
        }
        
//        DispatchQueue.global().async {
//            let task = self.session.dataTask(with: requestURL) { data, response, error in
//                if let error {
//                    print(error)
//                }
//                
//                guard let data else {
//                    print("Error: Did not receive data")
//                    return
//                }
//                
//                guard let response = response as? HTTPURLResponse, (200 ..< 300) ~= response.statusCode else {
//                    print("Error: HTTP request failed")
//                    return
//                }
//                
//                if let genresEntity = try? JSONDecoder().decode(GenresEntity.self, from: data) {
//                    DispatchQueue.main.async {
//                        complition(genresEntity.genres)
//                    }
//                }
//               
//            }
//            task.resume()
//        }
    }
}

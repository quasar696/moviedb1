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
    
    // When logging in for the first time, the apiKey should be taken from the default keyChan that we retrieved from the website.
    //Later, the apiKey will be replaced with the one received from the sessionId.
    //TODO: - get apikey from keyChain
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
    
    private let headers: HTTPHeaders = [
        "accept": "application/json",
        "Authorization": "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI3OWNlOTBhZWNhNzJlMGE3YjYyNTMyMWI4MzI0MDQwZCIsIm5iZiI6MTcyODc5NDQ0MC4xODcsInN1YiI6IjY3MGI0ZjQ4YmJiMWE5ZTgxYzYxZDhjNCIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ._nycG6LFJWydrsiUdRKEjquvV7CnX1R8J7-HNuSrfBM"
    ]
    
    func loadMovie(theme: String, complition: @escaping (Movie) -> ()) {
        urlComponents.path = "/3/movie/\(theme)"
        guard let requestURL = urlComponents.url else {return}
        
        DispatchQueue.global().async {
            AF.request(requestURL).responseJSON { response in
                guard let data = response.data  else {
                    print("Error: Did not receive data")
                    return
                }
                
                if let movies = try? JSONDecoder().decode(Movie.self, from: data) {
                    DispatchQueue.main.async {
                        complition(movies)
                    }
                }
            }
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
    }
    
    func loadVideos(movieID: Int, complition: @escaping ([Video]) -> ()) {
        urlComponents.path = "/3/movie/\(movieID)/videos"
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
                
                if let videoDetails = try? JSONDecoder().decode(VideoEntity.self, from: data) {
                    DispatchQueue.main.async {
                        complition(videoDetails.results)
                    }
                }
            }
            task.resume()
        }
    }
    
    func getRequestToken(completion: @escaping (APIResult<RequestTokenModel>) -> Void) {
        var components = urlComponents
        components.path = "/3/authentication/token/new"
        components.queryItems = nil
        
        guard let requestUrl = components.url else {
            completion(.failure(.unknown))
            return
        }
        
        AF.request(requestUrl, headers: headers).responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    let requestTokenModel = try JSONDecoder().decode(RequestTokenModel.self, from: data)
                    completion(.success(requestTokenModel))
                } catch {
                    completion(.failure(.incorrectJSON))
                }
            case .failure(let error):
                completion(.failure(.unknown))
            }
        }
    }
    
    func validateWithLogin(requestBody: [String: Any], completion: @escaping (APIResult<RequestTokenModel>) -> Void) {
        var components = urlComponents
        components.path = "/3/authentication/token/validate_with_login"
        var requestHeaders = headers
        requestHeaders["Content-type"] = "application/json"
        
        guard let requestUrl = components.url else {
            completion(.failure(.unknown))
            return
        }
        
        AF.request(requestUrl, method: .post, parameters: requestBody, encoding: JSONEncoding.default, headers: requestHeaders)
            .responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    let requestTokenModel = try JSONDecoder().decode(RequestTokenModel.self, from: data)
                    completion(.success(requestTokenModel))
                } catch {
                    completion(.failure(.incorrectJSON))
                }
            case .failure(let error):
                completion(.failure(.unknown))
            }
        }
    }
    
    func createSession(requestBody: [String: Any], completion: @escaping (APIResult<String>) -> Void) {
        var components = urlComponents
        components.path = "/3/authentication/session/new"
        var requestHeaders = headers
        requestHeaders["Content-Type"] = "application/json"
        
        guard let requestUrl = components.url else {
            completion(.failure(.unknown))
            return
        }
        
        AF.request(requestUrl, method: .post, parameters: requestBody, encoding: JSONEncoding.default, headers: requestHeaders)
            .responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    if let responseData = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                        
                        if let success = responseData["success"] as? Bool, success,
                           let sessionId = responseData["session_id"] as? String {
                            completion(.success(sessionId))
                        } else {
                            completion(.failure(.failedWith(reason: "Failed to create session: \(responseData)")))
                        }
                    } else {
                        completion(.failure(.incorrectJSON))
                    }
                } catch {
                    print("Error parsing response: \(error)")
                    completion(.failure(.unknown))
                }
            case .failure(let error):
                print("Request failed with error: \(error)")
                completion(.failure(.unknown))
            }
        }
    }
}

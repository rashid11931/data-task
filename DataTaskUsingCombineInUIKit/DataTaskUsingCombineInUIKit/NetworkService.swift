//
//  NetworkService.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//


import Foundation
import Combine

protocol NetworkServiceCombinePublisherProtocol {
    // It uses Future publisher
    func fetchDataWithFuture(urlString: String) -> Future<[Post], NetworkServiceError>
    // It is using Just and Fail publisher
    func fetchDataWithDataTaskPublisher(baseURL: String) -> AnyPublisher<[Post], NetworkServiceError>
    // Using Deferred + Future to lazy creation of Future until subscriber is attached
    func fetchdataWithDefferedPublisher(baseURL: String) -> AnyPublisher<[Post], NetworkServiceError>
}

class NetworkServiceCombinePublisher: NetworkServiceCombinePublisherProtocol {

    func fetchDataWithFuture(urlString: String) -> Future<[Post], NetworkServiceError> {
        return Future { [weak self] promise in
            
            guard let url = URL(string: urlString) else {
                promise(.failure(.invalidUrl))
                return
            }
            self?.callUrlSession(url, promise)
        }
    }
    
    func fetchDataWithDataTaskPublisher(baseURL: String) -> AnyPublisher<[Post], NetworkServiceError>{
        
        guard let url = URL(string: baseURL) else {
            return Fail(error: NetworkServiceError.invalidUrl).eraseToAnyPublisher()
        }
        
        let publisher = URLSession.shared.dataTaskPublisher(for: url)
        
        return publisher
            .mapError { _ in
                NetworkServiceError.invalidResponse
            }
            .flatMap { output ->  AnyPublisher<[Post], NetworkServiceError> in
                Just(output.data)
                    .decode(type: [Post].self, decoder: JSONDecoder())
                    .mapError { _ in
                        NetworkServiceError.decodingError
                    }
                    .eraseToAnyPublisher()
            }.eraseToAnyPublisher()
    }
    
    func fetchdataWithDefferedPublisher(baseURL: String) -> AnyPublisher<[Post], NetworkServiceError> {
        return Deferred {
            return Future { [weak self] promise in
                
                guard let url = URL(string: baseURL) else {
                    promise(.failure(.invalidUrl))
                    return
                }
                self?.callUrlSession(url, promise)
            }
        }
        .eraseToAnyPublisher()
    }
    
}




extension NetworkServiceCombinePublisher {
    
    private func callUrlSession(_ url: URL, _ promise: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        URLSession.shared.dataTask(with: URLRequest(url: url)) { data, response, error in
            
            guard error == nil else {
                promise(.failure(.serverNotFound))
                return
            }
            
            guard let httpURLResponse = response as? HTTPURLResponse, (200...300).contains(httpURLResponse.statusCode)  else {
                promise(.failure(.invalidResponse))
                return
            }
            
            guard let data  else {
                promise(.failure(.badStatusCode(httpURLResponse.statusCode)))
                return
            }
            do {
                let posts = try JSONDecoder().decode([Post].self, from: data)
                promise(.success(posts))
            } catch let error as DecodingError {
                print("erro: \(String(describing: error.failureReason))")
            } catch {
                print("Erro: \(error)")
            }
        }.resume()
    }
}


enum NetworkServiceError: Error {
    
    case invalidUrl
    case serverNotFound
    case client404
    case invalidResponse
    case parserError
    case badStatusCode(Int)
    case decodingError
}

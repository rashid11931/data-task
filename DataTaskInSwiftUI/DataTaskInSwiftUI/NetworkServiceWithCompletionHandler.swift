//
//  NetworkServiceWithCompletionHandler.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import Foundation


import Foundation

// URLSession + CompletionHandler
protocol NetworkServiceWithCompletionHandlerProtocol {

    func fetchDataForUrlRequestWithCompletion(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void)
    func fetchDataTaskWithDelegate(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void)
}


class NetworkServiceWithCompletionHandler: NSObject, NetworkServiceWithCompletionHandlerProtocol {
    
    func fetchDataForUrlRequestWithCompletion(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
    
        let urlRequest = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 60)
    
        URLSession.shared.dataTask(with: urlRequest) { [weak self] data, response, error in
            
            guard let httpResponse = response as? HTTPURLResponse, (200...300).contains(httpResponse.statusCode) else {
                completion(.failure(.invalidResponse))
                return
            }
            guard let data = data else {
                completion(.failure(.serverNotFound))
                return
            }
            self?.decodeData(data, completion)
        }.resume()
    }
    
    func fetchDataTaskWithDelegate(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let urlRequest = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 60)
        let task = URLSession.shared.dataTask(with: urlRequest) // it is just get the object of URLSessionDataTask
        task.delegate = self
        task.resume()
    }
}


extension NetworkServiceWithCompletionHandler: URLSessionTaskDelegate {
    
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
       // print("receive request")
        return (.useCredential, nil)
    }
}


extension NetworkServiceWithCompletionHandler {
    
    private func decodeData(_ data: Data, _ completion: (Result<[Post], NetworkServiceError>) -> Void) {
        do {
            let posts = try JSONDecoder().decode([Post].self, from: data)
            completion(.success(posts))
        } catch let error as DecodingError {
            
            switch error {
            case .valueNotFound(let type, let context):
                print("Value not found for type \(type): \(context.debugDescription)")
            case let .typeMismatch(type, context):
                print("Type mismatch for type \(type): \(context.debugDescription)")
            case .keyNotFound(let key, let context):
                print("Key '\(key)' not found: \(context.debugDescription)")
            case .dataCorrupted(let context):
                print("Data corrupted:  \(context.debugDescription)")
            @unknown default:
                print("Unexpected error: \(error)")
            }
            
            completion(.failure(.parserError))
        }
        catch {
            print("Unexpected error: \(error)")
            completion(.failure(.parserError))
        }
    }
}

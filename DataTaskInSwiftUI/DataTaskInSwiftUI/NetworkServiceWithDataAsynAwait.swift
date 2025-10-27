//
//  NetworkServiceWithDataAsynAwait.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import Foundation


// URLSession + async/await
protocol NetworkServiceWithDataAsyncAwaitProtocol {
    // Uisng async - await
    func fetchDataForURLRequest(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) async throws
    
    func fetchDataFromURL(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) async throws

}

class NetworkServiceWithDataAsynAwait: NetworkServiceWithDataAsyncAwaitProtocol {
    
    func fetchDataForURLRequest(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) async throws {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let urlRequest = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 60)
    
        let (data, httpResponse) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpRes = httpResponse as? HTTPURLResponse, (200...300).contains(httpRes.statusCode) else {
            completion(.failure(.invalidResponse))
            return
        }
        decodeData(data, completion)
    }
     
    func fetchDataFromURL(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) async throws {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let (data, httpResponse) = try await URLSession.shared.data(from: url)
        
        guard let httpRes = httpResponse as? HTTPURLResponse, (200...300).contains(httpRes.statusCode) else {
            completion(.failure(.invalidResponse))
            return
        }
        
        decodeData(data, completion)
    }
    
}


// MARK: Utility
extension NetworkServiceWithDataAsynAwait {
    
    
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

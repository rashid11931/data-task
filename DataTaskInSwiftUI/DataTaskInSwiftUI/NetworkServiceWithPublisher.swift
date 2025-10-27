//
//  NetworkServiceWithPublisher.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import Foundation
import Combine

// URLSession + Publisher || Combine framework
protocol NetworkServiceWithPublisherProtocol {

    func fetchDataTaskPublisher(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void)
}


class NetworkServiceWithPublisher: NetworkServiceWithPublisherProtocol {
    
    var cancellable: Set<AnyCancellable> = []
}

// .sink Subscriber is only for caller of these when you want to implement all these things

// MARK:  Type 1:
extension NetworkServiceWithPublisher {
    
    //MARK: Normal
    func fetchDataTaskPublisher(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let publisher = URLSession.shared.dataTaskPublisher(for: url)
        
        publisher
            .map(\.data)
            .decode(type: [Post].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished: print("Finished")
                case .failure(let error):
                    print("failure")
                }
            } receiveValue: { posts in
                completion(.success(posts))
            }
            .store(in: &cancellable)
    }
    
    // 🔹 Way 1: Inspect(data, resopnse) before mapping
    func fetchDataTaskPublisherWithResponseAndData(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let publisher = URLSession.shared.dataTaskPublisher(for: url)
        
        publisher
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkServiceError.invalidResponse
                }
                guard (200..<300).contains(httpResponse.statusCode) else {
                    throw NetworkServiceError.badStatusCode(httpResponse.statusCode)
                }
                return data
                
            }
            .decode(type: [Post].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished: print("Finished")
                case .failure(let error):
                    print("failure")
                }
            } receiveValue: { posts in
                completion(.success(posts))
            }
            .store(in: &cancellable)
    }

   // 🔹 Way 2: Expose response along with data
    func fetchDataTaskPublisherWithResponseAndData2(urlString: String, completion: @escaping (Result<[Post], NetworkServiceError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidUrl))
            return
        }
        let publisher = URLSession.shared.dataTaskPublisher(for: url)
        publisher
            .map {($0.data, $0.response)} // this line is optional
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished: print("Finished")
                case .failure(let error):
                    print("failure")
                }
            } receiveValue: {[weak self] data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(.invalidResponse))
                    return
                }
                        // then decode `data` yourself
                guard (200..<300).contains(httpResponse.statusCode) else {
                    completion(.failure(.badStatusCode(httpResponse.statusCode)))
                    return
                }
                self?.decodeData(data, completion)
            }
            .store(in: &cancellable)
    }
}

// MARK:  Type 2:
extension NetworkServiceWithPublisher {

    struct NetworkResponse<T: Decodable> {
        var value: T
        var response: HTTPURLResponse
    }
    // 🔹 Way 3: Custom Publisher / Wrapper
    //MARK: USING AnyPublisher
    func fetchDataTaskPublisher(url: URL) -> AnyPublisher<NetworkResponse<[Post]>, NetworkServiceError> {
        
        URLSession.shared.dataTaskPublisher(for: url)
            .tryMap { output in
                guard let httpResponse = output.response as? HTTPURLResponse else {
                    throw NetworkServiceError.invalidResponse
                }
                let decoded = try JSONDecoder().decode([Post].self, from: output.data)
                return NetworkResponse(value: decoded, response: httpResponse)
            }
            .mapError { error in
                        // Map system errors (URLError, DecodingError, etc.) into your domain errors
                        if let serviceError = error as? NetworkServiceError {
                            return serviceError
                        }
                        if error is DecodingError {
                            return .parserError
                        }
                        if let urlError = error as? URLError {
                            return .serverNotFound
                        }
                return .client404
                    }
            .eraseToAnyPublisher()
    }
}

// MARK: Utility
extension NetworkServiceWithPublisher {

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

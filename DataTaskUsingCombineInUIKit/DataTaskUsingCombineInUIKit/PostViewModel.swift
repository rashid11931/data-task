//
//  PostViewModel.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//


import Foundation
import Combine

class PostViewModel: ObservableObject {
    
    @Published var posts: [Post] = []
    @Published var searchQuery: String = ""   // <- New: input binding
    
    
    
    var text: String = "" {
        didSet {
            textObserver?(text)
        }
    }
    var textObserver: ((String) -> ())?
    
    private var networkService: NetworkServiceCombinePublisherProtocol
    
    init(networkService: NetworkServiceCombinePublisherProtocol) {
        self.networkService = networkService
    }
    
    
    let passthroughSubject = PassthroughSubject<[Post], NetworkServiceError>()
    
    let currentValueSubject = CurrentValueSubject<[Post], Never>([])
    
    var cancellable: Set<AnyCancellable> = []
    
    func fetchDataWithFuture(baseURL: String) {
        networkService.fetchDataWithFuture(urlString: baseURL)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                print("completioned")
            } receiveValue: { [weak self] posts in
                self?.posts = posts
                self?.passthroughSubject.send(posts)
                self?.currentValueSubject.send(posts)
            }
            .store(in: &cancellable)
    }
    
    
    func fetchDataWithDataTaskPublisher(baseURL: String) {
        networkService.fetchDataWithDataTaskPublisher(baseURL: baseURL)
            .sink { completion in
                print("completion")
            } receiveValue: { [weak self] posts in
                guard let self else { return }
                self.posts = posts
                self.passthroughSubject.send(posts)
                self.currentValueSubject.send(posts)
            }
            .store(in: &cancellable)

    }
    
    func fetchDataWithDeferredFuturePublisher(baseURL: String) {
        networkService.fetchdataWithDefferedPublisher(baseURL: baseURL)
            .sink { competion in
                print("completion")
            } receiveValue: { [weak self] posts in
                self?.posts = posts
            }
            .store(in: &cancellable)
    }
    
    func updateMockPost() {
        self.searchQuery = "mango"
        self.text = "Login"
    }
}

//
//  ContentView.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var vm = ContentViewModelCombine(
        networkService: NetworkServiceCombinePublisher()
    )
    
    @State private var passthroughLog: String = "PassthroughSubject log:\n"
    @State private var currentValueLog: String = "CurrentValueSubject log:\n"
    
    var body: some View {
        VStack(spacing: 20) {
            Text("📡 Posts count: \(vm.posts.count)")
                .font(.headline)
            
            Button("Fetch Posts") {
                vm.fetchDataWithFuture(baseURL: "https://jsonplaceholder.typicode.com/posts")
            }
            .buttonStyle(.borderedProminent)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(passthroughLog)
                        .font(.footnote)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(currentValueLog)
                        .font(.footnote)
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
            
            MyContainer {
                Text("Custom View 1")
                Text("Custom View 2")
            }
        }
        .onAppear {
            
            NetworkServiceError.client404.printType()
            // 🔹 Subscribe to PassthroughSubject
            vm.passthroughSubject
                .sink(receiveCompletion: { _ in },
                      receiveValue: { posts in
                    passthroughLog += "🔔 Received \(posts.count) posts\n"
                })
                .store(in: &vm.cancellable)
            
            // 🔹 Subscribe to CurrentValueSubject
            vm.currentValueSubject
                .sink { posts in
                    currentValueLog += "💾 Current value: \(posts.count) posts\n"
                }
                .store(in: &vm.cancellable)
        }
    }
}

#Preview {
    ContentView()
}

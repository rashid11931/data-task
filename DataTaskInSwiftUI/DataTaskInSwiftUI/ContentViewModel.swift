//
//  ContentViewModel.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import Foundation
import SwiftUI



enum NetworkServiceError: Error {
    
    case invalidUrl
    case serverNotFound
    case client404
    case invalidResponse
    case parserError
    case badStatusCode(Int)
    case decodingError
    
    @ViewBuilder
    func buildContent() -> some View {
        Text("Hello")
        Text("World") // ❌ Error: "Extra expression in function"
    }
    
    func printType() {
        
        print(type(of: buildContent()))
    }
    
    
    
}

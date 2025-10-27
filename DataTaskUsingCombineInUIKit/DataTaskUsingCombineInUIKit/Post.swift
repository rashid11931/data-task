
//
//  Post.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import Foundation

struct Post: Codable, Identifiable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

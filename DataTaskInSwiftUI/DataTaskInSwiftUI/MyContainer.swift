//
//  MyContainer.swift
//  DataTaskInSwiftUI
//
//  Created by MD RASHID IQUBAL on 02/09/25.
//

import SwiftUI

struct MyContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    
    var body: some View {
        VStack {
            content
        }
    }
    
}



//
//  DemoA.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 02/09/25.
//

import Foundation

class DemoA {
    
    private var name: String = "Rashid"
    fileprivate let userID: String = "007"
}

extension DemoA {
    
    func getUserNameAndIdFromA () -> String {
        return name + userID
    }
}

class DemoB {
    // can't access private value, because only with declaration context
    let a = DemoA()
    func getUserNameAndIdFromB() -> String {
        a.userID
    }
}


private extension Int {
    func squared() -> Int { self * self } // internal
}



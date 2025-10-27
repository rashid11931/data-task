//
//  ExtensionFile.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import UIKit
import Combine


extension UITextField {
    
    var textFiledPusblisher: AnyPublisher<String, Never> {
        NotificationCenter.default.publisher(for: UITextField.textDidChangeNotification, object: self)
            .compactMap { notification in
                let realObj = notification.object as? UITextField
                return realObj?.text
            }.eraseToAnyPublisher()
    }
}

//
//  PostViewController.swift
//  DataTaskUsingCombineInUIKit
//
//  Created by MD RASHID IQUBAL on 30/08/25.
//

import UIKit
import Combine

class PostViewController: UIViewController {

    private let viewModel: PostViewModel = PostViewModel(networkService: NetworkServiceCombinePublisher())
    private var cancellables = Set<AnyCancellable>()
    
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var fetchButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

       // viewModelBindingUsingClousreAndPropertyObserver()
        bindingViewModelUsingCombineAndUIViewPublisher()
        
        viewModel.fetchDataWithDataTaskPublisher(baseURL: Constants.baseURL)
    }

    
    @IBAction func saveButtonClicked(_ sender: UIButton) {
        
        print("Saved: \(viewModel.searchQuery)")
        
        print("Saved title text: \(viewModel.text)")
    }
    @IBAction func fetchButtonClicked(_ sender: UIButton) {
        viewModel.updateMockPost()
    }
    
    
    private func bindingViewModelUsingCombineAndUIViewPublisher() {
        
        // ViewModel - View
        viewModel.$posts
            .sink { posts in
                /// update tableview
            }.store(in: &cancellables)
        
        
        
        // SearchQuery
        
        //One Way ViewModel -> View
        viewModel.$searchQuery
            .sink { [weak self] text in
                guard let self else { return }
                self.saveButton.titleLabel?.text = text
                print("🔄 ViewModel searchQuery updated:", text)
            }
            .store(in: &cancellables)
        
        // Two Way View -> ViewModel
        textField.textFiledPusblisher
            .assign(to: \.searchQuery, on: viewModel)
            .store(in: &cancellables)
        
    }
    
    
    // using closure and property-observer in ViewModel
    private func viewModelBindingUsingClousreAndPropertyObserver() {
        
        textField.addTarget(self, action: #selector(titleChanged), for: .editingChanged)
        
        viewModel.textObserver = {[weak self] text in
            self?.saveButton.titleLabel?.text = text
        }
    }
    
    @objc private func titleChanged(_ sender: UITextField) {
        viewModel.text = sender.text ?? ""
    }
}


//
//  BaseViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 16.12.2024.
//

import UIKit
import Lottie

class BaseViewController: UIViewController {
    
    // MARK: - Properties
    
    private let loadingView: LoadingView = {
        let view = LoadingView()
        view.layer.zPosition = 10
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        view.alpha = 0
        view.frame = view.bounds
        view.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        return view
    }()

    // MARK: - ViewController lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLoadingView()
    }
    
    func showLoader() {
        DispatchQueue.main.async { [weak self] in
            self?.loadingView.startLoading()
        }
    }
    
    func hideLoader() {
        DispatchQueue.main.async { [weak self] in
            self?.loadingView.stopLoading()
        }
    }
    
    // MARK: - Private methods

    private func setupLoadingView() {
        view.addSubview(loadingView)
        
        loadingView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
}

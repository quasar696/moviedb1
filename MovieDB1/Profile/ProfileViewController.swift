//
//  ProfileViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 18.12.2024.
//

import UIKit

class ProfileViewController: UIViewController {
    
    private var networkManager = NetworkManager.shared
    
    private var loginText: String?
    private var passwordText: String?
    
    private lazy var loginTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Enter login"
        field.borderStyle = .roundedRect
        return field
    }()
    
    private lazy var passwordTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Password"
        field.borderStyle = .roundedRect
        return field
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton()
        button.setTitle("Log In", for: .normal)
        button.backgroundColor = .gray
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()

    }
    
    private func setupUI() {
        view.backgroundColor = .white
        
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        
        [loginTextField, passwordTextField, loginButton].forEach {
            view.addSubview($0)
        }
        
        loginTextField.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.left.right.equalToSuperview().inset(16)
        }
        
        passwordTextField.snp.makeConstraints {
            $0.top.equalTo(loginTextField.snp.bottom).offset(16)
            $0.left.right.equalTo(loginTextField)
        }
        
        loginButton.snp.makeConstraints {
            $0.top.equalTo(passwordTextField.snp.bottom).offset(24)
            $0.left.right.equalTo(loginTextField)
            $0.height.equalTo(50)
        }
        
    }
    
    @objc
    private func didTapLogin() {
        loginText = loginTextField.text
        passwordText = passwordTextField.text
        
        guard let loginText, let passwordText else { return }
        
        networkManager.getRequestToken { [weak self] result in
            switch result {
            case .success(let dataModel):
                if dataModel.success {
                    let requestData: ValidateAuthenticationModel = .init(username: loginText, password: passwordText, requestToken: dataModel.requestToken)
                    self?.validateWithLogin(with: requestData)

                }
            case .failure(let error):
                break
            }
        }
    }
    
    private func validateWithLogin(with data: ValidateAuthenticationModel) {
        
        
        networkManager.validateWithLogin(requestBody: data.toDictionary(), completion: { [weak self] result in
            switch result {
            case .success(let dataModel):
                if dataModel.success {
                    let requestData = ["request_token": dataModel.requestToken]
                    self?.createSession(with: requestData)

                }
            case .failure(let error):
                break
            }
        })
    }
    
    private func createSession(with requestBody: [String : Any]) {
        networkManager.createSession(requestBody: requestBody) { result in
            switch result {
            case .success(let sessionId):
                // TODO: - save sessionId to keyChain
                print("My session id: \(sessionId)")
            case .failure(let errorData):
                if case .serverError(let error) = errorData {
                    print("serverError: \(error)")
                } else if case .failedWith(let reason) = errorData {
                    print("failedWith: \(reason)")
                }
            }
        }
    }
}

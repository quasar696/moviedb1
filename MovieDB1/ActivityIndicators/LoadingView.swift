//
//  LoadingView.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 16.12.2024.
//

import UIKit
import Lottie

class LoadingView: UIView {
    
    private enum Constants {
        static let animationViewSize: CGSize = .init(width: 100, height: 200)
    }
    
    // MARK: - Properties
    
    var isLoading = false
    
    private let containerView = UIView()
    
    private let animationView: LottieAnimationView = {
        let view = LottieAnimationView()
        let animation = LottieAnimation.named("main_loader")
        view.animation = animation
        view.contentMode = .scaleAspectFit
        view.animationSpeed = 1.25
        view.backgroundBehavior = .pauseAndRestore
        return view
    }()
    
    private let backgroundAnimationView: LottieAnimationView = {
        let view = LottieAnimationView()
        let animation = LottieAnimation.named("snow")
        view.animation = animation
        view.contentMode = .scaleAspectFit
        view.animationSpeed = 1.25
        view.backgroundBehavior = .pauseAndRestore
        return view
    }()
    
    // MARK: - Inits
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        alpha = 0
        setupAnimation()
        handleNewYearPeriod()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Public methods
    func startLoading() {
        if isLoading { return }
        
        isLoading = true
        animationView.play(fromProgress: animationView.currentProgress, toProgress: 1, loopMode: .loop)
        
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1
        }
    }
    func stopLoading() {
        isLoading = false
        
        UIView.animate(withDuration: 0.25, animations: { [weak self] in
            self?.alpha = 0
        }) { [weak self] _ in
            self?.animationView.stop()
        }
    }
    
    // MARK: - Private methods
    
    private func setupAnimation() {
        addSubview(containerView)
        
        containerView.addSubview(animationView)
        
        containerView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        animationView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(Constants.animationViewSize)
        }
    }
    
    private func handleNewYearPeriod() {
        let dateFormater = DateFormatter()
        dateFormater.dateFormat = "dd/MM/yyyy"
        dateFormater.timeZone = TimeZone(identifier: "Asia/Almaty")
        
        let newYearDays = UserDefaults.standard.integer(forKey: "isNewYearPeriod")
        let newYearSettedDay = UserDefaults.standard.string(forKey: "newYearSettedDay")
        
        let currentDay = dateFormater.string(from: Date())
        
        
        if newYearDays <= 2 && currentDay != newYearSettedDay {
            UserDefaults.standard.set(newYearDays + 1, forKey: "isNewYearPeriod")
            UserDefaults.standard.set(currentDay, forKey: "newYearSettedDay")
        
        }
        
        let finalNewYearDays = UserDefaults.standard.integer(forKey: "isNewYearPeriod")

        if finalNewYearDays <= 2 {
            animationView.animation = LottieAnimation.named("new_year_tree")
        }
    }
}

//
//  ActorImageCollectionViewCell.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 16.12.2024.
//

import UIKit

class ActorImageCollectionViewCell: UICollectionViewCell {
    
    static let identifier = "ActorImageCollectionViewCell"
    
    private var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with image: String) {
        self.imageView.image = UIImage(named: image)
    }
    
    private func setupUI() {
        backgroundColor = .clear

        contentView.addSubview(imageView)
        
        imageView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.left.right.equalToSuperview().inset(20)
            $0.top.bottom.equalToSuperview()
        }
    }
    
}

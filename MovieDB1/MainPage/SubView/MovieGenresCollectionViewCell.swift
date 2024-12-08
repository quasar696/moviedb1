//
//  GenreCollectionViewCell.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 29.10.2024.
//

import UIKit

class MovieGenresCollectionViewCell: UICollectionViewCell {
    
    static let identifier = "GenreCollectionViewCell"
    
    private lazy var title: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .regular)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with title: String) {
        self.title.text = title
    }
    
    func configureCustomTitle(with font: UIFont) {
        self.title.font = font
    }
    
    private func setupUI() {
        backgroundColor = .blue
        clipsToBounds = true
        layer.cornerRadius = 11
        contentView.addSubview(title)
        
        title.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(4)
            $0.left.right.equalToSuperview().inset(16)
        }
    }
}

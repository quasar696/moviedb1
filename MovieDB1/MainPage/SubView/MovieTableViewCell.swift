//
//  MovieTableViewCell.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit
import Kingfisher

class MovieTableViewCell: UITableViewCell {

    lazy var imageMovie: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.masksToBounds = true
        imageView.layer.cornerRadius = 15
        return imageView
    }()
    
    lazy var labelMovie: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        return label
    }()
    
    lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUi()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with title: String, and imagePath: String) {
        labelMovie.text = title
        let urlString = "https://image.tmdb.org/t/p/w500" + imagePath
        let url = URL(string: urlString)!
        imageMovie.kf.setImage(with: url)
    }
    
    func setupUi() {
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(stackView)
        [imageMovie, labelMovie].forEach {
            stackView.addArrangedSubview($0)
        }
        stackView.snp.makeConstraints {
            $0.top.equalTo(contentView).offset(5)
            $0.leading.equalTo(contentView)
            $0.trailing.equalTo(contentView)
            $0.bottom.equalTo(contentView).inset(5)
        }

        imageMovie.snp.makeConstraints {
            $0.height.equalTo(440)
            $0.leading.equalTo(contentView).offset(33)
            $0.trailing.equalTo(contentView).inset(33)
        }

    }
}

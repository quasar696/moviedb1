//
//  MovieTableViewCell.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit

class MovieTableViewCell: UITableViewCell {

    lazy var posterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    lazy var titleLable: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        return label
    }()
    
    lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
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
    
    func setupUi() {
        contentView.addSubview(stackView)
        [posterImageView, titleLable].forEach {
            stackView.addArrangedSubview($0)
        }
        stackView.snp.makeConstraints {
            $0.top.equalTo(contentView).offset(5)
            $0.leading.equalTo(contentView)
            $0.trailing.equalTo(contentView)
            $0.bottom.equalTo(contentView).inset(5)
        }

        posterImageView.snp.makeConstraints {
            $0.height.equalTo(440)
            $0.leading.equalTo(contentView).offset(33)
            $0.trailing.equalTo(contentView).inset(33)
        }

    }
}

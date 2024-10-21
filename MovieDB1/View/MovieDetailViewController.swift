//
//  MovieDetailViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 21.10.2024.
//

import UIKit
import SnapKit


class MovieDetailViewController: UIViewController {
    
    private lazy var posterImageView: UIImageView = {
        let image = UIImageView()
        image.contentMode = .scaleAspectFit
        return image
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 48, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var releaseDateLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 16, weight: .bold)
            label.textColor = .black
            label.textAlignment = .left
            return label
        }()
    
    private lazy var genresCollectionView: UICollectionView = {
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .horizontal
            layout.minimumLineSpacing = 8
            
            let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
            collectionView.dataSource = self
            collectionView.delegate = self
            collectionView.backgroundColor = .white
            collectionView.showsHorizontalScrollIndicator = false
            collectionView.register(GenreCollectionViewCell.self, forCellWithReuseIdentifier: GenreCollectionViewCell.identifier)
            return collectionView
        }()
    
    var movieID: Int?
    private var movieDetail: MovieDetail?
    private var genres: [Genre] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        apiCall()
        setupUI()
    }
    
    private func apiCall() {
        guard let movieID else { return }
        NetworkManager.shared.loadMovieDetail(movieID: movieID) { result in
            self.movieDetail = result
            guard let movieDetail = self.movieDetail else { return }
            NetworkManager.shared.loadImage(posterPath: movieDetail.posterPath!) { result in
                self.posterImageView.image = result
            }
            self.titleLabel.text = movieDetail.title
            if let releaseDate = movieDetail.releaseDate {
                            self.releaseDateLabel.text = "Release date: \(self.extractYear(from: releaseDate))"
                        } else {
                            self.releaseDateLabel.text = "Release date: N/A"
                        }
            
            self.genres = movieDetail.genres ?? []
            self.genresCollectionView.reloadData()
        }
    }
    
    private func extractYear(from dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if let date = dateFormatter.date(from: dateString) {
            let calendar = Calendar.current
            let year = calendar.component(.year, from: date)
            return String(year)
        }
        return "N/A"
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        [posterImageView, titleLabel, releaseDateLabel, genresCollectionView].forEach {
            view.addSubview($0)
        }

        posterImageView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).inset(5)
            make.centerX.equalToSuperview()
            make.height.equalTo(424)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(posterImageView.snp.bottom).offset(10)
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide.snp.bottom).inset(10)
        }
        releaseDateLabel.snp.makeConstraints { make in
                    make.top.equalTo(titleLabel.snp.bottom).offset(10)
                    make.leading.equalToSuperview().inset(16)
                    make.trailing.equalToSuperview().inset(16)
                    make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide.snp.bottom).inset(10)
        }
        genresCollectionView.snp.makeConstraints { make in
                    make.top.equalTo(releaseDateLabel.snp.bottom).offset(10)
                    make.leading.equalToSuperview().inset(16)
                    make.trailing.equalToSuperview().inset(16)
                    make.width.equalTo(view.snp.width).multipliedBy(0.5)
                    make.height.equalTo(50)
                }
    }
}


// MARK: - UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
extension MovieDetailViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return genres.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GenreCollectionViewCell.identifier, for: indexPath) as! GenreCollectionViewCell
        cell.configure(with: genres[indexPath.item].name!)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let genreName = genres[indexPath.item].name
        let width = genreName!.size(withAttributes: [.font: UIFont.systemFont(ofSize: 16)]).width + 20
        return CGSize(width: width, height: 40)
    }
}

// MARK: - GenreCollectionViewCell
class GenreCollectionViewCell: UICollectionViewCell {
    
    static let identifier = "GenreCollectionViewCell"
    
    private lazy var genreLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(genreLabel)
        genreLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(5)
        }
        contentView.layer.cornerRadius = 20
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.blue.cgColor
        contentView.layer.backgroundColor = UIColor.blue.cgColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with genre: String) {
        genreLabel.text = genre
    }
}

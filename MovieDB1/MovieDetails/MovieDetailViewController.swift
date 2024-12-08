//
//  MovieDetailViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 21.10.2024.
//

import UIKit
import SnapKit
import Kingfisher

class MovieDetailViewController: UIViewController {
    
    var movieID: Int?
    private var movieDetail: MovieDetail?
    private var genres: [Genre] = []
    private var networkManager = NetworkManager.shared
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var imageMovie: UIImageView = {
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
        collectionView.register(MovieGenresCollectionViewCell.self, forCellWithReuseIdentifier: MovieGenresCollectionViewCell.identifier)
        return collectionView
    }()
    
    private lazy var releaseGenresStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()
    
    private lazy var starStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 5
        return stack
    }()
    
    private lazy var ratingStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 5
        return stack
    }()
    
    private lazy var voteLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var voteCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    private lazy var horizontalStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        loadData()
        setupUI()
    }

    private func loadData() {
        guard let movieID else { return }
        networkManager.loadMovieDetail(movieID: movieID) { [weak self] result in
            self?.movieDetail = result
            
            guard let movieDetail = self?.movieDetail else { return }
            guard let posterPath = result.posterPath else { return }
            
            let urlString = "https://image.tmdb.org/t/p/w500" + posterPath
            let url = URL(string: urlString)!
            self?.imageMovie.kf.setImage(with: url)

            self?.titleLabel.text = movieDetail.title
            if let releaseDate = movieDetail.releaseDate {
                self?.releaseDateLabel.text = "Release date: \(self?.extractYear(from: releaseDate))"
            } else {
                self?.releaseDateLabel.text = "Release date: N/A"
            }
            self?.genres = movieDetail.genres ?? []
            self?.genresCollectionView.reloadData()
            self?.setRatingStar(rating: movieDetail.voteAverage ?? 0)
            self?.voteCountLabel.text = movieDetail.voteCount ?? 0 > 1000 ? "\((movieDetail.voteCount ?? 0)/1000)K" :  "\(movieDetail.voteCount ?? 0)"
            self?.voteLabel.text = "\(String(format: "%.1f", movieDetail.voteAverage ?? 0))/10"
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
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)


        [imageMovie, titleLabel, horizontalStackView].forEach {
            contentView.addSubview($0)
        }

        let genresContainer = UIView()
        genresContainer.addSubview(genresCollectionView)

        genresCollectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(50)
        }

        [releaseDateLabel, genresContainer].forEach {
            releaseGenresStackView.addArrangedSubview($0)
        }

        [starStackView, voteLabel, voteCountLabel].forEach {
            ratingStackView.addArrangedSubview($0)
        }

        [releaseGenresStackView, ratingStackView].forEach {
            horizontalStackView.addArrangedSubview($0)
        }

        scrollView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalTo(scrollView)
        }
        
        imageMovie.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(424)
        }

        titleLabel.snp.makeConstraints {
            $0.top.equalTo(imageMovie.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        horizontalStackView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(-10)
        }
    }


    private func setRatingStar(rating: Double) {
        let ratingCorrect = rating / 2
        let fullStar = UIImage(systemName: "star.fill")
        let emptyStar = UIImage(systemName: "star")
        let halfStar = UIImage(systemName: "star.leadinghalf.filled")

        for i in 0..<5 {
            let image = UIImageView()
            image.tintColor = .systemYellow
            if ratingCorrect >= Double(i) {
                image.image = fullStar
            } else if ratingCorrect >= Double(i) - 0.5 {
                image.image = halfStar
            } else {
                image.image = emptyStar
            }
            starStackView.addArrangedSubview(image)
        }
    }
}


// MARK: - UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
extension MovieDetailViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return genres.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MovieGenresCollectionViewCell.identifier, for: indexPath) as! MovieGenresCollectionViewCell
        cell.configure(with: genres[indexPath.item].name!)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let genreName = genres[indexPath.item].name
        let width = genreName!.size(withAttributes: [.font: UIFont.systemFont(ofSize: 16)]).width + 20
        return CGSize(width: width, height: 40)
    }
}

//
//  MainViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit
import SnapKit

class MainViewController: UIViewController {
    
    private var networkManager = NetworkManager.shared
    private var titleLabelYPosition: Constraint!
    private var allMovies: [Result] = []
    
    private var genres: [Genre] = [.init(id: 1, name: "All")] {
        didSet {
            self.genresCollectionView.reloadData()
        }
    }
    private lazy var movies: [Result] = [] {
        didSet {
            self.movieTableView.reloadData()
        }
    }
    
    lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "MovieDB"
        label.alpha = 0
        label.font = UIFont.systemFont(ofSize: 42, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private lazy var movieTableView: UITableView = {
        let table = UITableView()
        table.delegate = self
        table.dataSource = self
        table.register(MovieTableViewCell.self, forCellReuseIdentifier: "cell")
        table.separatorStyle = .none
        table.showsVerticalScrollIndicator = false
        return table
    }()
    
    private lazy var genresCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 0, right: 16)
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.register(MovieGenresCollectionViewCell.self, forCellWithReuseIdentifier: MovieGenresCollectionViewCell.identifier)
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animate()
    }
    
    func animate() {
        UIView.animate(withDuration: 0.5, delay: 0.5) {
            self.titleLabel.alpha = 1
        } completion: { _ in
            UIView.animate(withDuration: 0.7, delay: 0.3) {
                self.titleLabel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            } completion: { _ in
                UIView.animate(withDuration: 0.45, delay: 0.45, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.8, options: .curveEaseIn) {
                    self.invokeAnimatedTitleLabelUp()
                } completion: { _ in
                    UIView.animate(withDuration: 0.3, delay: 0.3) {
                        self.containerView.alpha = 1
                    }
                }
            }
        }
    }
    
    private func invokeAnimatedTitleLabelUp() {
        titleLabelYPosition.update(offset: -(view.safeAreaLayoutGuide.layoutFrame.size.height / 2 - 16))
        view.layoutSubviews()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        containerView.alpha = 0
                
        [titleLabel, containerView].forEach {
            view.addSubview($0)
        }
        
        [genresCollectionView, movieTableView].forEach {
            containerView.addSubview($0)
        }
        
        titleLabel.snp.makeConstraints {
            titleLabelYPosition = $0.centerY.equalToSuperview().constraint
            $0.centerX.equalToSuperview()
        }
        
        containerView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.left.right.bottom.equalToSuperview()
        }
        
        genresCollectionView.snp.makeConstraints {
            $0.top.left.right.equalToSuperview()
            $0.height.equalTo(50)
        }

        movieTableView.snp.makeConstraints {
            $0.top.equalTo(genresCollectionView.snp.bottom).offset(10)
            $0.leading.equalTo(view.safeAreaLayoutGuide)
            $0.trailing.equalTo(view.safeAreaLayoutGuide)
            $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    private func loadData() {
        networkManager.loadMovie { [weak self] result in
            self?.allMovies = result.results
            self?.movies = result.results
        }
        networkManager.loadGenres { [weak self] genres in
            genres.forEach { genre in
                self?.genres.append(genre)
            }
        }
    }
    
    private func obtainMovieList(with genreId: Int) {
        guard genreId != 1 else {
            movies = allMovies
            return
        }
        
        movies = allMovies.filter{ movie in
            movie.genreIDS.contains(genreId)
        }
    }
}

extension MainViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = movieTableView.dequeueReusableCell(withIdentifier: "cell") as! MovieTableViewCell
        let movie = movies[indexPath.row]
        
        cell.configure(with: movie.title, and: movie.posterPath)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let movie = movies[indexPath.row]
        let vc = MovieDetailViewController()
        vc.movieID = movie.id
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
}

// MARK: - UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
extension MainViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return genres.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = genresCollectionView.dequeueReusableCell(withReuseIdentifier: MovieGenresCollectionViewCell.identifier, for: indexPath) as! MovieGenresCollectionViewCell
        cell.configure(with: genres[indexPath.row].name!)
        cell.configureCustomTitle(with: UIFont.systemFont(ofSize: 14))
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let genreName = genres[indexPath.item].name
        return CGSize(width: 150, height: 35)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        obtainMovieList(with: genres[indexPath.row].id!)
    }
}

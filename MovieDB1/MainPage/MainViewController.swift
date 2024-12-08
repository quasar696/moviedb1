//
//  MainViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit

class MainViewController: UIViewController {
    
    private var networkManager = NetworkManager.shared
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
    
    lazy var movieDBLabel: UILabel = {
        let label = UILabel()
        label.text = "MovieDB"
        label.font = UIFont.systemFont(ofSize: 36, weight: .bold)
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
//        layout.minimumLineSpacing = 8
        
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
    
    private func setupUI() {
        view.backgroundColor = .white
        [genresCollectionView, movieDBLabel, movieTableView].forEach {
            view.addSubview($0)
        }
        genresCollectionView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.left.right.equalToSuperview()
            $0.height.equalTo(50)
        }
        
        movieDBLabel.snp.makeConstraints {
            $0.top.equalTo(genresCollectionView.snp.bottom).offset(16)
            $0.leading.equalTo(view.safeAreaLayoutGuide).offset(41)
            $0.trailing.equalTo(view.safeAreaLayoutGuide).inset(41)
        }

        movieTableView.snp.makeConstraints {
            $0.top.equalTo(movieDBLabel.snp.bottom).offset(10)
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

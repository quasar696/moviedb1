//
//  MainViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit
import SnapKit
import CoreData

class MainViewController: UIViewController {
    
    private enum Constants {
        static let collectionViewWidth: CGFloat = 150
    }
    
    private var networkManager = NetworkManager.shared
    private var titleLabelYPosition: Constraint!
    private var allMovies: [Result] = []
    private var themes = Themes.allCases
    private var favoriteMovies: [NSManagedObject] = []
    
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
    
    lazy var containerView = UIView()
    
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
        collectionView.register(CustomCollectionViewCell.self, forCellWithReuseIdentifier: CustomCollectionViewCell.identifier)
        return collectionView
    }()
    
    private lazy var themesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 0, right: 16)
        layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.register(CustomCollectionViewCell.self, forCellWithReuseIdentifier: CustomCollectionViewCell.identifier)
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadGenres()
        loadMovies(theme: .nowPlaying)
        loadFavoriteMovies()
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
        
        [themesCollectionView, genresCollectionView, movieTableView].forEach {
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
        
        themesCollectionView.snp.makeConstraints {
            $0.top.left.right.equalToSuperview()
            $0.height.equalTo(50)
        }
        
        genresCollectionView.snp.makeConstraints {
            $0.top.equalTo(themesCollectionView.snp.bottom).offset(8)
            $0.left.right.equalToSuperview()
            $0.height.equalTo(50)
        }

        movieTableView.snp.makeConstraints {
            $0.top.equalTo(genresCollectionView.snp.bottom).offset(10)
            $0.leading.equalTo(view.safeAreaLayoutGuide)
            $0.trailing.equalTo(view.safeAreaLayoutGuide)
            $0.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    private func loadGenres() {
        networkManager.loadGenres { [weak self] genres in
            genres.forEach { genre in
                self?.genres.append(genre)
            }
        }
    }
    
    private func loadFavoriteMovies() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let mangedContext = appDelegate.persistentContainer.viewContext
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "FavoriteMovies")
        
        do {
            favoriteMovies = try mangedContext.fetch(fetchRequest)
        } catch let error as NSError{
            print("Could not fech from core data. Error: \(error)")
        }
    }

    private func loadMovies(theme: Themes) {
        networkManager.loadMovie(theme: theme.urlPath) { [weak self] result in
            self?.allMovies = result.results
            self?.movies = result.results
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
    
    private func saveFavoriteMovie(with movie: Result) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let mangedContext = appDelegate.persistentContainer.viewContext
        
        guard let entity = NSEntityDescription.entity(forEntityName: "FavoriteMovies", in: mangedContext) else { return }
        
        let favoriteMovie = NSManagedObject(entity: entity, insertInto: mangedContext)
        favoriteMovie.setValue(movie.id, forKey: "id")
        favoriteMovie.setValue(movie.title, forKey: "title")
        favoriteMovie.setValue(movie.posterPath, forKey: "posterPath")
        
        do {
            try mangedContext.save()
        } catch let error as NSError{
            print("Could not save to core data. Error: \(error)")
        }
    }
    
    private func deleteFavoriteMovie(with movie: Result) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let managedContext = appDelegate.persistentContainer.viewContext
        
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "FavoriteMovies")
        fetchRequest.predicate = NSPredicate(format: "id == %@", "\(movie.id)")
        
        do {
            let results = try managedContext.fetch(fetchRequest)
            if let data = results.first {
                managedContext.delete(data)
            }
            try managedContext.save()
        } catch let error as NSError {
            print("Could not delete from Core Data. Error: \(error)")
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
        
        let isFavoriteMovie = self.favoriteMovies.contains { ($0.value(forKeyPath: "id") as? Int) == movie.id }
        cell.togleFavoriteImage(with: isFavoriteMovie)
        
        cell.didTapFavorite = { [weak self] in
            guard let self else { return }
            let isFavoriteMovie = self.favoriteMovies.contains { ($0.value(forKeyPath: "id") as? Int) == movie.id }
            
            if isFavoriteMovie {
                self.deleteFavoriteMovie(with: movie)
            } else {
                self.saveFavoriteMovie(with: movie)
            }
            self.loadFavoriteMovies()
            self.movieTableView.reloadData()
        }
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
        if collectionView == self.themesCollectionView {
            themes.count
        } else {
            genres.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == self.themesCollectionView {
            let cell = themesCollectionView.dequeueReusableCell(withReuseIdentifier: CustomCollectionViewCell.identifier, for: indexPath) as! CustomCollectionViewCell
            cell.configure(with: themes[indexPath.row].key)
            cell.configureCustomTitle(with: UIFont.systemFont(ofSize: 14))
            return cell
        } else {
            let cell = genresCollectionView.dequeueReusableCell(withReuseIdentifier: CustomCollectionViewCell.identifier, for: indexPath) as! CustomCollectionViewCell
            cell.configure(with: genres[indexPath.row].name!)
            cell.configureCustomTitle(with: UIFont.systemFont(ofSize: 14))
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: Constants.collectionViewWidth, height: 35)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.themesCollectionView {
            obtainMovieList(with: genres[indexPath.row].id!)
        } else {
            obtainMovieList(with: genres[indexPath.row].id!)
        }
        
    }
}

//
//  FavoriteViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 18.12.2024.
//

import UIKit
import SnapKit
import CoreData

class FavoriteViewController: UIViewController {
    
        private lazy var favoriteMovies: [NSManagedObject] = [] {
            didSet {
                self.movieTableView.reloadData()
            }
        }
                
        lazy var titleLabel: UILabel = {
            let label = UILabel()
            label.text = "Favorites"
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

        override func viewDidLoad() {
            super.viewDidLoad()
            setupUI()
        }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)            
        loadMovies()
    }
        
        private func setupUI() {
            view.backgroundColor = .white
                    
            [titleLabel, movieTableView].forEach {
                view.addSubview($0)
            }
            
            titleLabel.snp.makeConstraints {
                $0.top.equalTo(view.safeAreaLayoutGuide)
                $0.centerX.equalToSuperview()
            }

            movieTableView.snp.makeConstraints {
                $0.top.equalTo(titleLabel.snp.bottom).offset(16)
                $0.left.right.bottom.equalToSuperview()
            }
        }

        private func loadMovies() {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
            let mangedContext = appDelegate.persistentContainer.viewContext
            
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "FavoriteMovies")
            
            do {
                favoriteMovies = try mangedContext.fetch(fetchRequest)
            } catch let error as NSError{
                print("Could not fech from core data. Error: \(error)")
            }

        }
    }

    extension FavoriteViewController: UITableViewDelegate, UITableViewDataSource {
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            favoriteMovies.count
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = movieTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MovieTableViewCell
            let movie = favoriteMovies[indexPath.row]
            
            let title = movie.value(forKeyPath: "title") as? String
            let posterPath = movie.value(forKeyPath: "posterPath") as? String
            
            cell.configure(with: title ?? "", and: posterPath ?? "")
            return cell
        }
        
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            let movie = favoriteMovies[indexPath.row]
            let vc = MovieDetailViewController()
            
            let id = movie.value(forKeyPath: "id") as? Int
            vc.movieID = id ?? 0
            navigationController?.pushViewController(vc, animated: true)
        }
        
        
}

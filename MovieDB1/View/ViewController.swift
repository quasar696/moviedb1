//
//  ViewController.swift
//  MovieDB1
//
//  Created by Abilchanov Aibar on 05.10.2024.
//

import UIKit

class ViewController: UIViewController {
    lazy var movieDBLabel: UILabel = {
        let label = UILabel()
        label.text = "MovieDB"
        label.font = UIFont.systemFont(ofSize: 36, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var movieTableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.register(MovieTableViewCell.self, forCellReuseIdentifier: "cell")
        table.separatorStyle = .none
        return table
    }()
    
    var movies: [Result] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        apiRequest()
    }
    
    func apiRequest() {
        NetworkManager.shared.loadMovie { result in
            self.movies = result.results
            self.movieTableView.reloadData()
        }
    }

    func setupUI() {
        view.backgroundColor = .white
        [movieDBLabel, movieTableView].forEach {
            view.addSubview($0)
        }
        movieDBLabel.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(10)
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

}

extension ViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = movieTableView.dequeueReusableCell(withIdentifier: "cell") as! MovieTableViewCell
        let movie = movies[indexPath.row]
        
        NetworkManager.shared.loadImage(posterPath: movie.posterPath) { image in
            cell.posterImageView.image = image
        }
        cell.titleLable.text = movie.title
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let movie = movies[indexPath.row]
        let vc = MovieDetailViewController()
        vc.movieID = movie.id
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
}


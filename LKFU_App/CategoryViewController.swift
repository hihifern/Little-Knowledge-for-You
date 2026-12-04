//
//  CategoryViewController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 2/12/26.
//

import UIKit

struct CategoryItem {
    let id: Int
    let name: String
    let iconName: String
}

class CategoryCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        layer.cornerRadius = 16
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.06
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 3)

        contentView.backgroundColor = .clear
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 0
        contentView.layer.masksToBounds = true

        iconImageView.contentMode = .scaleAspectFit
        iconImageView.clipsToBounds = true
        iconImageView.backgroundColor = .clear
        iconImageView.tintColor = .white

        titleLabel.font = UIFont(name: "Poppins-Bold", size: 15) ?? .boldSystemFont(ofSize: 15)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        iconImageView.center = CGPoint(x: contentView.bounds.midX, y: 46)
        titleLabel.center.x = contentView.bounds.midX
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: 16).cgPath
    }
}

class CategoryViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UISearchBarDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    private let allCategories: [CategoryItem] = [
        CategoryItem(id: 1, name: "General", iconName: "square.grid.2x2"),
        CategoryItem(id: 2, name: "Geography", iconName: "globe.americas"),
        CategoryItem(id: 3, name: "History", iconName: "book.closed"),
        CategoryItem(id: 4, name: "Language", iconName: "character.book.closed"),
        CategoryItem(id: 5, name: "Science", iconName: "atom"),
        CategoryItem(id: 6, name: "Weird Facts", iconName: "sparkles")
    ]
    
    private var categories: [CategoryItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        categories = allCategories
        collectionView.dataSource = self
        collectionView.delegate = self
        
        // ค้นหา UISearchBar บนหน้าจอให้อัตโนมัติเพื่อให้พิมพ์ค้นหาหมวดหมู่ได้ด้วย
        if let searchBar = view.subviews.first(where: { $0 is UISearchBar }) as? UISearchBar {
            searchBar.delegate = self
            searchBar.placeholder = "Search category..."
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.backButtonTitle = "Back"
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    // MARK: - UISearchBarDelegate
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines) //ข้อความที่ตัดช่องว่างหัว-ท้าย
        if keyword.isEmpty {
            categories = allCategories
        } else { // ไม่สนตัวพิมพ์เล็กหรือพิมพ์ใหญ่
            categories = allCategories.filter { $0.name.localizedCaseInsensitiveContains(keyword) }
        }
        collectionView.reloadData()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    // MARK: - UICollectionViewDataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCollectionViewCell
        let item = categories[indexPath.item]
        cell.titleLabel.text = item.name
        cell.iconImageView.contentMode = .scaleAspectFit
        cell.iconImageView.clipsToBounds = true
        let symbolConfiguration = UIImage.SymbolConfiguration(pointSize: 28, weight: .medium)
        cell.iconImageView.image = UIImage(systemName: item.iconName, withConfiguration: symbolConfiguration)
        return cell
    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 16
        let totalSpacing = spacing * 3
        let width = (collectionView.bounds.width - totalSpacing) / 2
        return CGSize(width: width, height: 125)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    // MARK: - กดเลือกหมวดหมู่แล้วเปิดไปหน้า CategoryFactsViewController
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        view.endEditing(true)
        let selected = categories[indexPath.item]
        
        guard let destination = storyboard?.instantiateViewController(withIdentifier: "CategoryFactsViewController") as? CategoryFactsViewController else {
            print("ไม่พบ Storyboard ID: CategoryFactsViewController")
            return
        }
        
        destination.categoryID = selected.id
        destination.categoryName = selected.name
        destination.title = selected.name
        destination.hidesBottomBarWhenPushed = true
        
        if let nav = navigationController {
            nav.setNavigationBarHidden(false, animated: true)
            nav.pushViewController(destination, animated: true)
        } else {
            destination.modalPresentationStyle = .fullScreen
            present(destination, animated: true)
        }
    }
}

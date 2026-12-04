//
//  FavouriteViewController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import UIKit

final class FavouriteViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    
    private var savedFacts: [FactItem] = []
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Favourite"
        label.font = UIFont(name: "Poppins-Bold", size: 28) ?? .boldSystemFont(ofSize: 28)
        label.textColor = .label
        return label
    }()
    
    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "ยังไม่มีรายการโปรด\nกดปุ่มหัวใจที่การ์ดความรู้เพื่อบันทึกไว้ที่นี่"
        label.font = UIFont(name: "Poppins-Regular", size: 15) ?? .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // (ตารางแสดงรายการ) แบบเขียนโค้ดล้วน (Programmatic UI) แทนการลากวางใน Storyboard
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.dataSource = self
        tv.delegate = self
        tv.backgroundColor = .systemBackground
        return tv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }
    
    // โหลดข้อมูลใหม่ทุกครั้งที่กดสลับมาที่แท็บ favourite
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadFavourites()
    }
    
    // setupUI Autolayout
    private func setupUI() {
        view.addSubview(headerLabel)
        view.addSubview(tableView)
        view.addSubview(emptyLabel)
        
        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            tableView.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // ข้อความตอนไม่มีข้อมูล (emptyLabel):
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }
    
    private func loadFavourites() {
        savedFacts = AppDatabase.shared.fetchAllFavourites()
        emptyLabel.isHidden = !savedFacts.isEmpty
        tableView.isHidden = savedFacts.isEmpty
        tableView.reloadData()
    }
    
    // MARK: - UITableViewDataSource
    // กำหนด จำนวนแถว และ หน้าตาข้อมูลในแต่ละแถว ของตาราง
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return savedFacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "FavCell")
        let item = savedFacts[indexPath.row]
        
        var content = cell.defaultContentConfiguration()
        content.text = item.heading
        content.textProperties.font = UIFont(name: "Poppins-Bold", size: 15) ?? .boldSystemFont(ofSize: 15)
        content.textProperties.numberOfLines = 2
        
        content.secondaryText = item.subtext
        content.secondaryTextProperties.font = UIFont(name: "Poppins-Regular", size: 13) ?? .systemFont(ofSize: 13)
        content.secondaryTextProperties.color = .secondaryLabel
        content.secondaryTextProperties.numberOfLines = 2
        
        content.image = UIImage(systemName: "heart.fill")
        content.imageProperties.tintColor = .systemRed
        
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    
    // แตะที่รายการเพื่อเปิดอ่านเนื้อหาเต็ม
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = savedFacts[indexPath.row]
        let alert = UIAlertController(title: item.heading, message: "\n" + item.subtext, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ปิด", style: .cancel))
        present(alert, animated: true)
    }
    
    // ปัดขวา: แชร์ความรู้
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let shareAction = UIContextualAction(style: .normal, title: "Share") { [weak self] _, _, completionHandler in
            guard let self = self else { return }
            let item = self.savedFacts[indexPath.row]
            let shareText = "💡 \(item.heading)\n\n\(item.subtext)\n\n— จากแอป LKFU"
            
            let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
            self.present(activityVC, animated: true)
            completionHandler(true)
        }
        shareAction.image = UIImage(systemName: "square.and.arrow.up")
        shareAction.backgroundColor = .systemBlue
        
        return UISwipeActionsConfiguration(actions: [shareAction])
    }
    
    // ปัดซ้าย: ลบออกจากรายการโปรด
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completionHandler in
            guard let self = self else { return }
            let item = self.savedFacts[indexPath.row]
            AppDatabase.shared.toggleFavourite(fact: item)
            self.loadFavourites()
            completionHandler(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

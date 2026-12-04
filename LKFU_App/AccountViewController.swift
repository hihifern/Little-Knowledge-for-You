//
//  AccountViewController.swift
//  LKFU_App
//

import UIKit

final class AccountViewController: UIViewController {
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var achievementScrollView: UIScrollView!
    
    private let achievementStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        profileImageView?.layer.cornerRadius = (profileImageView?.bounds.width ?? 80) / 2
        profileImageView?.clipsToBounds = true
        profileImageView?.contentMode = .scaleAspectFill
        
        setupScrollView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        loadUserAndAchievements()
    }
    
    private func setupScrollView() {
        if achievementScrollView == nil {
            achievementScrollView = view.subviews.first(where: { $0 is UIScrollView }) as? UIScrollView
        }
        guard let scrollView = achievementScrollView else { return }
        
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        
        if achievementStackView.superview == nil {
            scrollView.addSubview(achievementStackView)
            NSLayoutConstraint.activate([
                achievementStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
                achievementStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
                achievementStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 4),
                achievementStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -4),
                achievementStackView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
            ])
        }
    }
    
    // checkAndUnlockAchievement
    private func loadUserAndAchievements() {
        let savedUser = UserDefaults.standard.dictionary(forKey: "currentUser")
        let userID = (savedUser?["user_id"] as? Int64) ?? Int64(savedUser?["user_id"] as? Int ?? 1)
        
        var displayName = (savedUser?["username"] as? String) ?? "User"
        var displayEmail = (savedUser?["email"] as? String) ?? ""
        var avatarName = (savedUser?["profile_image"] as? String) ?? "avatar_default"
        
        if let dbUser = AppDatabase.shared.fetchUser(userID: userID) {
            displayName = dbUser.username
            displayEmail = dbUser.email
            if !dbUser.profileImage.isEmpty {
                avatarName = dbUser.profileImage
            }
        }
        
        usernameLabel?.text = displayName
        emailLabel?.text = displayEmail
        
        if let avatarImg = UIImage(named: avatarName) {
            profileImageView?.image = avatarImg
        } else {
            profileImageView?.image = UIImage(systemName: "person.crop.circle.fill")
        }
        
        achievementStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let achievements = AppDatabase.shared.fetchAchievements()
        for item in achievements {
            let badgeCard = makeBadgeCard(for: item)
            achievementStackView.addArrangedSubview(badgeCard)
        }
    }
    
    private func makeBadgeCard(for item: AchievementItem) -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 14
        card.clipsToBounds = true
        
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        
        let cleanName = (item.imageName as NSString).deletingPathExtension
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 30, weight: .semibold)
        let rawImage = UIImage(named: cleanName) ?? UIImage(systemName: item.isUnlocked ? "trophy.fill" : "lock.fill", withConfiguration: symbolConfig)
        
        if item.isUnlocked {
            imageView.image = rawImage
            imageView.tintColor = .systemYellow
            card.alpha = 1.0
        } else {
            imageView.image = rawImage?.withRenderingMode(.alwaysTemplate)
            imageView.tintColor = .systemGray3
            card.alpha = 0.55
        }
        
        let titleLbl = UILabel()
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        titleLbl.text = item.title
        titleLbl.font = UIFont(name: "Poppins-Medium", size: 11) ?? .systemFont(ofSize: 11, weight: .medium)
        titleLbl.textAlignment = .center
        titleLbl.numberOfLines = 2
        titleLbl.textColor = item.isUnlocked ? .label : .secondaryLabel
        
        card.addSubview(imageView)
        card.addSubview(titleLbl)
        
        NSLayoutConstraint.activate([
            card.widthAnchor.constraint(equalToConstant: 96),
            card.heightAnchor.constraint(equalToConstant: 100),
            
            imageView.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            imageView.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 42),
            imageView.heightAnchor.constraint(equalToConstant: 42),
            
            titleLbl.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 6),
            titleLbl.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 6),
            titleLbl.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -6),
            titleLbl.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -6)
        ])
        
        return card
    }
}

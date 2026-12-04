//
//  RandomViewController.swift
//  LKFU_App
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import UIKit

class RandomViewController: UIViewController {
    @IBOutlet weak var cardImageView: UIImageView!

    private let frameNames = [
        "card-back-01",
        "card-back-02",
        "card-back-03",
        "card-back-04",
        "card-front-05",
        "card-front-06",
        "card-front-07"
    ]

    // สร้าง array เก็บเกร็ดความรู้แล้วเอามาสุ่ม
    private var allDatabaseFacts: [FactItem] = []
    private var currentRandomFact: FactItem?

    private let resultTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Poppins-Bold", size: 13) ?? .boldSystemFont(ofSize: 13)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 3
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let resultDetailLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Poppins-Regular", size: 11.5) ?? .systemFont(ofSize: 11.5)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.75
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let hintLabel: UILabel = {
        let label = UILabel()
        label.text = "แตะที่ไพ่เพื่อสุ่มเกร็ดความรู้"
        label.font = UIFont(name: "Poppins-Regular", size: 15) ?? .systemFont(ofSize: 15)
        label.textColor = .systemGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var favoriteButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.image = UIImage(systemName: "heart")
        configuration.cornerStyle = .capsule
        let button = UIButton(configuration: configuration)
        button.tintColor = .systemPink
        button.isHidden = true // ซ่อนไว้ก่อนจนกว่าจะสุ่มไพ่ใบแรกออก
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        // โหลดข้อมูลจริงทั้ง 30 ข้อจาก LKFU.db
        allDatabaseFacts = AppDatabase.shared.fetchAllFactsFromAllCategories()

        setupOverlayUI()

        cardImageView.image = UIImage(named: "card-back-04")
        cardImageView.isUserInteractionEnabled = true

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapCard))
        cardImageView.addGestureRecognizer(tapGesture)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // อัปเดตสถานะหัวใจเผื่อไปกดลบในหน้า Favourite แล้วย้อนกลับมา
        updateFavoriteButtonUI()
    }

    private func setupOverlayUI() {
        cardImageView.addSubview(resultTitleLabel)
        cardImageView.addSubview(resultDetailLabel)
        view.addSubview(hintLabel)
        view.addSubview(favoriteButton)

        NSLayoutConstraint.activate([
            // จัดระยะขอบให้อยู่ในกรอบสีขาวด้านในของไพ่พอดี ไม่ทะลุขอบ
            resultTitleLabel.topAnchor.constraint(equalTo: cardImageView.topAnchor, constant: 105),
            resultTitleLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 82),
            resultTitleLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -82),

            resultDetailLabel.topAnchor.constraint(equalTo: resultTitleLabel.bottomAnchor, constant: 10),
            resultDetailLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 82),
            resultDetailLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -82),
            resultDetailLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardImageView.bottomAnchor, constant: -95),

            hintLabel.topAnchor.constraint(equalTo: cardImageView.bottomAnchor, constant: 16),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            favoriteButton.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 12),
            favoriteButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: 50),
            favoriteButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    @objc private func didTapCard() {
        cardImageView.isUserInteractionEnabled = false
        resultTitleLabel.isHidden = true
        resultDetailLabel.isHidden = true
        favoriteButton.isHidden = true
        hintLabel.text = "กำลังสุ่ม..."

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        var frames = frameNames.compactMap { UIImage(named: $0) }
        if let frontDefault = UIImage(named: "card-front-04") {
            frames.append(frontDefault)
        }

        let duration: TimeInterval = 0.6
        cardImageView.animationImages = frames
        cardImageView.animationDuration = duration
        cardImageView.animationRepeatCount = 1
        cardImageView.image = UIImage(named: "card-front-04")
        cardImageView.startAnimating()

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            guard let self else { return }

            UIImpactFeedbackGenerator(style: .light).impactOccurred()

            // สุ่มไม่ให้ซ้ำกับใบเดิมที่เพิ่งเปิดไป
            let candidates = self.allDatabaseFacts.filter { $0.rowID != self.currentRandomFact?.rowID }
            
            // เป็นฟังก์ชันมาตรฐานของ Swift ที่สุ่มหยิบเกร็ดความรู้จาก Array ที่เหลือขึ้นมา 1 ข้อเพื่อแสดงผลบนไพ่
            if let randomItem = (candidates.isEmpty ? self.allDatabaseFacts : candidates).randomElement() {
                self.currentRandomFact = randomItem
                self.resultTitleLabel.text = randomItem.heading
                self.resultDetailLabel.text = randomItem.subtext
                self.updateFavoriteButtonUI()
                self.favoriteButton.isHidden = false
            }

            self.resultTitleLabel.isHidden = false
            self.resultDetailLabel.isHidden = false
            self.hintLabel.text = "แตะที่ไพ่เพื่อสุ่มต่อ"
            self.cardImageView.isUserInteractionEnabled = true

            // ปลดล็อกเหรียญ Random Explorer พร้อมเด้ง Alert ทันทีที่เปิดไพ่ใบแรกสำเร็จ
            AppDatabase.shared.checkAndUnlockAchievement(title: "Random Explorer", on: self)
        }
    }

    private func updateFavoriteButtonUI() {
        guard let fact = currentRandomFact else { return }
        let isLiked = AppDatabase.shared.isFavourite(factRowID: fact.rowID)
        var config = favoriteButton.configuration
        config?.image = UIImage(systemName: isLiked ? "heart.fill" : "heart")
        favoriteButton.configuration = config
        favoriteButton.tintColor = isLiked ? .systemRed : .systemPink
    }

    @objc private func toggleFavorite() {
        guard let fact = currentRandomFact else { return }
        let isFav = AppDatabase.shared.toggleFavourite(fact: fact)
        updateFavoriteButtonUI()

        if isFav && AppDatabase.shared.countFavourites() >= 3 {
            AppDatabase.shared.checkAndUnlockAchievement(title: "Knowledge Collector", on: self)
        }
    }
}

//
//  CategoryFactsViewController.swift
//  LKFU_App
//

import UIKit

final class CategoryFactsViewController: UIViewController {
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var factTitleLabel: UILabel!
    @IBOutlet weak var factDetailLabel: UILabel!

    var categoryID: Int = 0
    var categoryName = ""

    private struct Fact {
        let rowID: String
        let categoryTable: String
        let title: String
        let detail: String
        var isEndCard = false
    }

    private var facts: [Fact] = []
    private var currentFactIndex = 0
    private var isFavorite = false
    private var isTransitioning = false
    private var deckCards: [UIView] = []
    private var deckWidthConstraint: NSLayoutConstraint!
    private var deckHeightConstraint: NSLayoutConstraint!

    private let deckView = UIView()
    private let hintLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "ปัดซ้ายหรือขวาเพื่อดูข้อถัดไป"
        label.font = UIFont(name: "Poppins-Regular", size: 13) ?? .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()

    private lazy var nextButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "ถัดไป"
        configuration.image = UIImage(systemName: "arrow.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 8
        configuration.cornerStyle = .capsule
        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(showNextFact), for: .touchUpInside)
        return button
    }()

    private lazy var favoriteButton: UIButton = {
        var configuration = UIButton.Configuration.tinted()
        configuration.image = UIImage(systemName: "heart")
        configuration.cornerStyle = .capsule
        let button = UIButton(configuration: configuration)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.accessibilityLabel = "Add to favorites"
        button.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        cardImageView?.isHidden = true
        factTitleLabel?.isHidden = true
        factDetailLabel?.isHidden = true

        // 1. ดึงข้อมูลจริงจาก LKFU.db ตามหมวดหมู่ที่กดมา
        let dbItems = AppDatabase.shared.fetchFacts(categoryID: categoryID)
        if dbItems.isEmpty {
            facts = [Fact(rowID: "", categoryTable: "", title: "ยังไม่มีข้อมูล", detail: "เนื้อหาของหมวดนี้จะแสดงที่นี่")]
        } else {
            facts = dbItems.map { item in
                Fact(rowID: item.rowID, categoryTable: item.categoryTable, title: item.heading, detail: item.subtext)
            }
        }
        facts.append(Fact(rowID: "", categoryTable: "", title: "หมดแล้ว!", detail: "คุณดูครบทุกข้อในหมวดนี้แล้ว", isEndCard: true))

        setupDeck()
        setupButtons()
        syncFavoriteStateFromDB()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = min(view.bounds.width - 88, 315)
        deckWidthConstraint.constant = width
        deckHeightConstraint.constant = width * 1.44
    }

    private func setupDeck() {
        deckView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deckView)

        deckWidthConstraint = deckView.widthAnchor.constraint(equalToConstant: 315)
        deckHeightConstraint = deckView.heightAnchor.constraint(equalToConstant: 453)
        NSLayoutConstraint.activate([
            deckView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            deckView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -75),
            deckWidthConstraint,
            deckHeightConstraint
        ])

        rebuildDeck()
    }

    private func makeCard(for index: Int) -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 22
        card.layer.cornerCurve = .continuous
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.systemGray5.cgColor
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.12
        card.layer.shadowRadius = 12
        card.layer.shadowOffset = CGSize(width: 0, height: 6)
        card.clipsToBounds = false

        let imageView = UIImageView(image: UIImage(named: "card-front-04"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        card.addSubview(imageView)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = facts[index].title
        titleLabel.font = facts[index].isEndCard
            ? (UIFont(name: "Poppins-Bold", size: 24) ?? .boldSystemFont(ofSize: 24))
            : (UIFont(name: "Poppins-Bold", size: 13) ?? .boldSystemFont(ofSize: 13))
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 3
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.8
        titleLabel.isUserInteractionEnabled = false

        let detailLabel = UILabel()
        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        detailLabel.text = facts[index].detail
        detailLabel.font = facts[index].isEndCard
            ? (UIFont(name: "Poppins-Bold", size: 15) ?? .boldSystemFont(ofSize: 15))
            : (UIFont(name: "Poppins-Regular", size: 11.5) ?? .systemFont(ofSize: 11.5))
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0
        detailLabel.adjustsFontSizeToFitWidth = true
        detailLabel.minimumScaleFactor = 0.75
        detailLabel.isUserInteractionEnabled = false

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: card.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: card.bottomAnchor)
        ])
        setupOverlayUI(on: imageView, titleLabel: titleLabel, detailLabel: detailLabel)

        return card
    }

    private func setupOverlayUI(on imageView: UIImageView, titleLabel: UILabel, detailLabel: UILabel) {
        imageView.addSubview(titleLabel)
        imageView.addSubview(detailLabel)
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 105),
            titleLabel.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 82),
            titleLabel.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -82),
            
            detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            detailLabel.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 82),
            detailLabel.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -82),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: imageView.bottomAnchor, constant: -95)
        ])
    }

    private func setupButtons() {
        let buttonStack = UIStackView(arrangedSubviews: [favoriteButton, nextButton])
        buttonStack.axis = .horizontal
        buttonStack.alignment = .center
        buttonStack.spacing = 18
        buttonStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(hintLabel)
        view.addSubview(buttonStack)
        NSLayoutConstraint.activate([
            favoriteButton.widthAnchor.constraint(equalToConstant: 52),
            favoriteButton.heightAnchor.constraint(equalToConstant: 52),
            nextButton.heightAnchor.constraint(equalToConstant: 52),
            nextButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
            buttonStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            buttonStack.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 12),
            buttonStack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            hintLabel.topAnchor.constraint(equalTo: deckView.bottomAnchor, constant: 20),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func rebuildDeck() { //จัดเรียงสำรับการ์ดซ้อนกัน 3 ใบ
        deckCards.forEach { $0.removeFromSuperview() }
        deckCards.removeAll()

        // การ์ด 3 ใบเหมือนให้ซ้อนกัน
        let lastIndex = min(currentFactIndex + 2, facts.count - 1)
        guard currentFactIndex <= lastIndex else { return }

        for index in (currentFactIndex...lastIndex).reversed() {
            let card = makeCard(for: index)
            deckView.addSubview(card)
            NSLayoutConstraint.activate([
                card.widthAnchor.constraint(equalTo: deckView.widthAnchor),
                card.heightAnchor.constraint(equalTo: deckView.heightAnchor),
                card.centerXAnchor.constraint(equalTo: deckView.centerXAnchor),
                card.centerYAnchor.constraint(equalTo: deckView.centerYAnchor)
            ])

            // ย่อขนาดและขยับลงล่างให้ดูซ้อนกันเป็นชั้น
            let depth = index - currentFactIndex
            let scale = 1 - CGFloat(depth) * 0.045
            card.transform = CGAffineTransform(translationX: 0, y: CGFloat(depth) * 12)
                .scaledBy(x: scale, y: scale)

            if index == currentFactIndex { // เปิดให้ลากนิ้วได้เฉพาะการ์ดใบบนสุด
                card.isUserInteractionEnabled = true
                card.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handleCardPan(_:))))
            }
            deckCards.append(card)
        }

        let reachedEnd = facts[currentFactIndex].isEndCard
        nextButton.isHidden = reachedEnd
        favoriteButton.isHidden = reachedEnd
        nextButton.isEnabled = !reachedEnd
        favoriteButton.isEnabled = !reachedEnd

        // ปลดล็อกเหรียญ Category Master เมื่อดูครบทุกข้อในหมวดหมู่
        if reachedEnd {
            AppDatabase.shared.checkAndUnlockAchievement(title: "Category Master", on: self)
        }
    }

    @discardableResult
    private func advanceCard(direction: CGFloat) -> Bool {
        guard
            !isTransitioning,
            currentFactIndex < facts.count - 1,
            let topCard = deckCards.last
        else { return false }

        isTransitioning = true
        nextButton.isEnabled = false
        favoriteButton.isEnabled = false
        topCard.isUserInteractionEnabled = false

        let destinationX = direction > 0
            ? view.bounds.width + topCard.bounds.width
            : -view.bounds.width - topCard.bounds.width
        UIView.animate(withDuration: 0.24, animations: {
            topCard.transform = CGAffineTransform(translationX: destinationX, y: 0)
                .rotated(by: direction > 0 ? 0.12 : -0.12)
        }, completion: { [weak self] _ in
            guard let self else { return }
            self.currentFactIndex += 1
            self.isTransitioning = false
            self.syncFavoriteStateFromDB()
            self.rebuildDeck()
        })
        return true
    }

    // 2. เช็กสถานะหัวใจของใบปัจจุบันจาก LKFU.db
    private func syncFavoriteStateFromDB() {
        guard currentFactIndex < facts.count, !facts[currentFactIndex].isEndCard else { return }
        let rowID = facts[currentFactIndex].rowID
        isFavorite = AppDatabase.shared.isFavourite(factRowID: rowID)
        showCurrentFavoriteState()
    }

    private func showCurrentFavoriteState() {
        var configuration = favoriteButton.configuration
        configuration?.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        favoriteButton.configuration = configuration
        favoriteButton.tintColor = isFavorite ? .systemRed : .systemPink
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

    @objc private func showNextFact() {
        advanceCard(direction: -1)
    }

    // 3. บันทึกหรือลบออกจากตาราง Favourites ทันทีเมื่อกดปุ่มหัวใจ
    @objc private func toggleFavorite() {
        guard currentFactIndex < facts.count, !facts[currentFactIndex].isEndCard else { return }
        let current = facts[currentFactIndex]
        let item = FactItem(rowID: current.rowID, categoryTable: current.categoryTable, heading: current.title, subtext: current.detail)
        isFavorite = AppDatabase.shared.toggleFavourite(fact: item)
        showCurrentFavoriteState()

        // ปลดล็อกเหรียญ Knowledge Collector เมื่อกดหัวใจครบ 3 ข้อขึ้นไป
        if isFavorite && AppDatabase.shared.countFavourites() >= 3 {
            AppDatabase.shared.checkAndUnlockAchievement(title: "Knowledge Collector", on: self)
        }
    }

    // ตรวจจับการลากนิ้ว
    @objc private func handleCardPan(_ gesture: UIPanGestureRecognizer) {
        guard let card = gesture.view else { return }
        let translation = gesture.translation(in: view)

        switch gesture.state {
        case .began:
            break
        case .changed:
            let rotation = min(max(translation.x / 1000, -0.18), 0.18)
            card.transform = CGAffineTransform(translationX: translation.x, y: translation.y * 0.25)
                .rotated(by: rotation)
        case .ended, .cancelled:
            if abs(translation.x) > 100 { // ลากเกิน 100px จะถือว่าปัดออก
                let didAdvance = advanceCard(direction: translation.x)
                if !didAdvance {
                    UIView.animate(withDuration: 0.2) {
                        card.transform = .identity
                    }
                }
            } else {
                UIView.animate(withDuration: 0.2) {
                    card.transform = .identity
                }
            }
        default:
            break
        }
    }
}

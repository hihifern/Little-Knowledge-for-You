import UIKit

final class CategoryFactsViewController: UIViewController {
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var factTitleLabel: UILabel!
    @IBOutlet weak var factDetailLabel: UILabel!

    var categoryID: Int = 0
    var categoryName = ""

    private struct Fact {
        let title: String
        let detail: String
    }

    private let sampleFacts: [Int: [Fact]] = [
        1: [
            Fact(title: "รู้หรือไม่?", detail: "หมึกมีหัวใจ 3 ดวง และเลือดของมันมีสีน้ำเงิน"),
            Fact(title: "เกร็ดทั่วไป", detail: "น้ำผึ้งที่เก็บไว้อย่างเหมาะสมสามารถเก็บได้นานมาก")
        ],
        2: [
            Fact(title: "ภูมิศาสตร์", detail: "ประเทศแคนาดามีทะเลสาบมากกว่าประเทศอื่น ๆ รวมกัน"),
            Fact(title: "ภูมิศาสตร์", detail: "ทะเลเดดซีอยู่ต่ำกว่าระดับน้ำทะเลมากกว่า 400 เมตร")
        ],
        3: [
            Fact(title: "ประวัติศาสตร์", detail: "มหาวิทยาลัยออกซ์ฟอร์ดมีการเรียนการสอนก่อนจักรวรรดิแอซเท็กถือกำเนิด"),
            Fact(title: "ประวัติศาสตร์", detail: "คลีโอพัตรามีชีวิตใกล้ยุคการลงจอดบนดวงจันทร์มากกว่าการสร้างมหาพีระมิด")
        ],
        4: [
            Fact(title: "ภาษา", detail: "บางภาษามีคำเรียกสีฟ้าและสีน้ำเงินแยกจากกันอย่างชัดเจน"),
            Fact(title: "ภาษา", detail: "ภาษาอังกฤษมีคำที่รับมาจากภาษาต่าง ๆ ทั่วโลกจำนวนมาก")
        ],
        5: [
            Fact(title: "วิทยาศาสตร์", detail: "แสงจากดวงอาทิตย์ใช้เวลาประมาณ 8 นาทีเดินทางมาถึงโลก"),
            Fact(title: "วิทยาศาสตร์", detail: "น้ำแข็งมีความหนาแน่นน้อยกว่าน้ำ จึงลอยอยู่บนผิวน้ำ")
        ],
        6: [
            Fact(title: "เรื่องแปลก", detail: "วอมแบตเป็นสัตว์ที่ขับถ่ายเป็นก้อนทรงลูกบาศก์"),
            Fact(title: "เรื่องแปลก", detail: "ผีเสื้อรับรสด้วยอวัยวะรับรสที่อยู่บริเวณเท้า")
        ]
    ]

    private var facts: [Fact] = []
    private var currentFactIndex = 0
    private var isFavorite = false
    private var panStartCenter: CGPoint = .zero
    private var deckCards: [UIView] = []
    private var deckWidthConstraint: NSLayoutConstraint!
    private var deckHeightConstraint: NSLayoutConstraint!

    private let deckView = UIView()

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

        cardImageView.isHidden = true
        factTitleLabel.isHidden = true
        factDetailLabel.isHidden = true

        facts = sampleFacts[categoryID] ?? [
            Fact(title: "ยังไม่มีข้อมูล", detail: "ตัวอย่างเนื้อหาของหมวดนี้จะแสดงที่นี่")
        ]

        setupDeck()
        setupButtons()
        showCurrentFavoriteState()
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
            deckView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -38),
            deckWidthConstraint,
            deckHeightConstraint
        ])

        for depth in (0..<3).reversed() {
            let card = makeCard(for: (currentFactIndex + depth) % facts.count)
            card.transform = CGAffineTransform(scaleX: 1 - CGFloat(depth) * 0.045, y: 1 - CGFloat(depth) * 0.045)
            card.center = CGPoint(x: deckView.bounds.midX, y: deckView.bounds.midY + CGFloat(depth) * 12)
            deckView.addSubview(card)
            deckCards.insert(card, at: 0)
        }

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleCardPan(_:)))
        deckCards.first?.addGestureRecognizer(pan)
        deckCards.first?.isUserInteractionEnabled = true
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
        titleLabel.font = UIFont(name: "Poppins-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.isUserInteractionEnabled = false
        card.addSubview(titleLabel)

        let detailLabel = UILabel()
        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        detailLabel.text = facts[index].detail
        detailLabel.font = UIFont(name: "Poppins-Regular", size: 15) ?? .systemFont(ofSize: 15)
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0
        detailLabel.isUserInteractionEnabled = false
        card.addSubview(detailLabel)

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: card.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 36),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -36),
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 0.35 * 453),
            detailLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 42),
            detailLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -42),
            detailLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 0.49 * 453),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -42)
        ])

        return card
    }

    private func setupButtons() {
        view.addSubview(favoriteButton)
        view.addSubview(nextButton)
        NSLayoutConstraint.activate([
            favoriteButton.centerYAnchor.constraint(equalTo: nextButton.centerYAnchor),
            favoriteButton.trailingAnchor.constraint(equalTo: nextButton.leadingAnchor, constant: -18),
            favoriteButton.widthAnchor.constraint(equalToConstant: 52),
            favoriteButton.heightAnchor.constraint(equalToConstant: 52),
            nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nextButton.topAnchor.constraint(equalTo: deckView.bottomAnchor, constant: 18),
            nextButton.heightAnchor.constraint(equalToConstant: 52),
            nextButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
            nextButton.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    private func refreshDeck() {
        guard facts.count > 0 else { return }
        while deckCards.count < 3 {
            let nextIndex = (currentFactIndex + deckCards.count) % facts.count
            let card = makeCard(for: nextIndex)
            card.transform = CGAffineTransform(scaleX: 0.91, y: 0.91)
            card.center = CGPoint(x: deckView.bounds.midX, y: deckView.bounds.midY + 24)
            deckView.insertSubview(card, at: 0)
            deckCards.insert(card, at: 0)
        }

        for (depth, card) in deckCards.enumerated() {
            card.isUserInteractionEnabled = depth == deckCards.count - 1
            let scale = 1 - CGFloat(depth) * 0.045
            card.transform = CGAffineTransform(scaleX: scale, y: scale)
            card.center = CGPoint(x: deckView.bounds.midX, y: deckView.bounds.midY + CGFloat(depth) * 12)
        }

        if let topCard = deckCards.last {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handleCardPan(_:)))
            topCard.addGestureRecognizer(pan)
            topCard.isUserInteractionEnabled = true
        }
    }

    private func advanceCard(direction: CGFloat) {
        guard let topCard = deckCards.last else { return }
        currentFactIndex = (currentFactIndex + 1) % facts.count
        isFavorite = false
        showCurrentFavoriteState()

        let destinationX = direction >= 0 ? view.bounds.maxX + topCard.bounds.width : -topCard.bounds.width
        UIView.animate(withDuration: 0.24, animations: {
            topCard.center = CGPoint(x: destinationX, y: topCard.center.y)
            topCard.transform = CGAffineTransform(rotationAngle: direction * 0.12)
        }, completion: { [weak self] _ in
            guard let self else { return }
            topCard.removeFromSuperview()
            self.deckCards.removeLast()
            self.refreshDeck()
        })
    }

    private func showCurrentFavoriteState() {
        var configuration = favoriteButton.configuration
        configuration?.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        favoriteButton.configuration = configuration
        favoriteButton.tintColor = isFavorite ? .systemRed : .systemPink
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

    @objc private func showNextFact() {
        advanceCard(direction: 1)
    }

    @objc private func toggleFavorite() {
        isFavorite.toggle()
        showCurrentFavoriteState()
    }

    @objc private func handleCardPan(_ gesture: UIPanGestureRecognizer) {
        guard let card = gesture.view else { return }
        let translation = gesture.translation(in: view)

        switch gesture.state {
        case .began:
            panStartCenter = card.center
        case .changed:
            card.center = CGPoint(x: panStartCenter.x + translation.x, y: panStartCenter.y + translation.y * 0.25)
            let rotation = min(max(translation.x / 1000, -0.18), 0.18)
            card.transform = CGAffineTransform(rotationAngle: rotation)
        case .ended, .cancelled:
            if abs(translation.x) > 100 {
                advanceCard(direction: translation.x)
            } else {
                UIView.animate(withDuration: 0.2) {
                    card.center = self.panStartCenter
                    card.transform = .identity
                }
            }
        default:
            break
        }
    }
}

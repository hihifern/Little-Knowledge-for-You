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

    private let sampleFacts: [(title: String, detail: String)] = [
        ("รู้หรือไม่?", "นากทะเลจะจับมือกันเวลานอน เพื่อไม่ให้ลอยแยกออกจากกันตามกระแสน้ำ"),
        ("เกร็ดอวกาศ", "1 วันบนดาวศุกร์ ยาวนานกว่า 1 ปีบนดาวศุกร์เสียอีก"),
        ("จิตวิทยาใกล้ตัว", "การเคี้ยวหมากฝรั่งขณะอ่านหนังสือ ช่วยกระตุ้นสมาธิและความจำระยะสั้นได้ดีขึ้น"),
        ("เรื่องน่ารู้ของสัตว์", "หัวใจของกุ้งอยู่ที่บริเวณส่วนหัวของมัน")
    ]

    private let resultTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Poppins-Bold", size: 16)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 2
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let resultDetailLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Poppins-Regular", size: 16)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let hintLabel: UILabel = {
        let label = UILabel()
        label.text = "แตะที่ไพ่เพื่อสุ่มเกร็ดความรู้"
        label.font = UIFont(name: "Poppins-Regular", size: 16)
        label.textColor = .systemGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupOverlayUI()

        cardImageView.image = UIImage(named: "card-back-04")
        cardImageView.isUserInteractionEnabled = true

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapCard))
        cardImageView.addGestureRecognizer(tapGesture)
    }

    private func setupOverlayUI() {
        cardImageView.addSubview(resultTitleLabel)
        cardImageView.addSubview(resultDetailLabel)
        view.addSubview(hintLabel)

        NSLayoutConstraint.activate([
            resultTitleLabel.topAnchor.constraint(equalTo: cardImageView.topAnchor, constant: 160),
            resultTitleLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 80),
            resultTitleLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -80),

            resultDetailLabel.topAnchor.constraint(equalTo: resultTitleLabel.bottomAnchor, constant: 20),
            resultDetailLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 90),
            resultDetailLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -90),

            hintLabel.topAnchor.constraint(equalTo: cardImageView.bottomAnchor, constant: 20),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func didTapCard() {
        cardImageView.isUserInteractionEnabled = false
        resultTitleLabel.isHidden = true
        resultDetailLabel.isHidden = true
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

            if let randomItem = self.sampleFacts.randomElement() {
                self.resultTitleLabel.text = randomItem.title
                self.resultDetailLabel.text = randomItem.detail
            }

            self.resultTitleLabel.isHidden = false
            self.resultDetailLabel.isHidden = false
            self.hintLabel.text = "แตะที่ไพ่เพื่อสุ่มต่อ"
            self.cardImageView.isUserInteractionEnabled = true
        }
    }
}

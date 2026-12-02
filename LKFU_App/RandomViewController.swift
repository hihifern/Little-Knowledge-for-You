//
//  RandomViewController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import UIKit

class RandomViewController: UIViewController {
    
    // เชื่อม @IBOutlet ตัวนี้กับ UIImageView ที่วางไว้ใน Main.storyboard
    @IBOutlet weak var cardImageView: UIImageView!
    
    // ลำดับเฟรมตอนหมุน (แก้ชื่อให้ตรงกับ 7 ไฟล์ใน Assets ของคุณ)
    private let frameNames: [String] = [
        "card-back-01",
        "card-back-02",
        "card-back-03",
        "card-back-04",
        "card-front-05",
        "card-front-06",
        "card-front-07"
    ]
    
    // ตัวอย่างชุดข้อมูลทดสอบ (เดี๋ยวเปลี่ยนเป็นดึงสุ่มจาก SQLite lkfu.db)
    private let sampleFacts: [(title: String, detail: String)] = [
        ("รู้หรือไม่?", "นากทะเลจะจับมือกันเวลานอน เพื่อไม่ให้ลอยแยกออกจากกันตามกระแสน้ำ"),
        ("เกร็ดอวกาศ", "1 วันบนดาวศุกร์ ยาวนานกว่า 1 ปีบนดาวศุกร์เสียอีก"),
        ("จิตวิทยาใกล้ตัว", "การเคี้ยวหมากฝรั่งขณะอ่านหนังสือ ช่วยกระตุ้นสมาธิและความจำระยะสั้นได้ดีขึ้น"),
        ("เรื่องน่ารู้ของสัตว์", "หัวใจของกุ้งอยู่ที่บริเวณส่วนหัวของมัน")
    ]
    
    private let resultTitleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont(name: "Poppins-Regular", size: 16)
        lbl.textColor = .black
        lbl.textAlignment = .center
        lbl.numberOfLines = 2
        lbl.isHidden = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let resultDetailLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont(name: "Poppins-Regular", size: 16)
        lbl.textColor = .darkGray
        lbl.textAlignment = .center
        lbl.numberOfLines = 0
        lbl.isHidden = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let hintLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "แตะที่ไพ่เพื่อสุ่มเกร็ดความรู้"
        lbl.font = UIFont(name: "Poppins-Regular", size: 16)
        lbl.textColor = .systemGray
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupOverlayUI()
        
        // ตั้งภาพเริ่มต้นเป็นหลังการ์ด 0 องศา (card-back-04)
        cardImageView.image = UIImage(named: "card-back-04")
        cardImageView.isUserInteractionEnabled = true
        
        // เพิ่มตัวรับการแตะบน UIImageView (กดซ้ำได้เรื่อยๆ จนกว่าจะหยุดสุ่ม)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapCard))
        cardImageView.addGestureRecognizer(tapGesture)
    }
    
    private func setupOverlayUI() {
        // วางข้อความผลลัพธ์ซ้อนทับลงบน cardImageView ที่มาจาก Storyboard
        cardImageView.addSubview(resultTitleLabel)
        cardImageView.addSubview(resultDetailLabel)
        view.addSubview(hintLabel)
        
        NSLayoutConstraint.activate([
            resultTitleLabel.topAnchor.constraint(equalTo: cardImageView.topAnchor, constant: 60),
            resultTitleLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 24),
            resultTitleLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -24),
            
            resultDetailLabel.topAnchor.constraint(equalTo: resultTitleLabel.bottomAnchor, constant: 16),
            resultDetailLabel.leadingAnchor.constraint(equalTo: cardImageView.leadingAnchor, constant: 24),
            resultDetailLabel.trailingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: -24),
            
            hintLabel.topAnchor.constraint(equalTo: cardImageView.bottomAnchor, constant: 20),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    @objc private func didTapCard() {
        // ปิดการกดชั่วคราวระหว่างหมุน และซ่อนข้อความรอบก่อนหน้า
        cardImageView.isUserInteractionEnabled = false
        resultTitleLabel.isHidden = true
        resultDetailLabel.isHidden = true
        hintLabel.text = "กำลังสุ่ม..."
        
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        // โหลดเฟรมแอนิเมชัน และปิดท้ายด้วย card-front-04 (หน้าตรง 0 องศา)
        var frames = frameNames.compactMap { UIImage(named: $0) }
        if let frontDefault = UIImage(named: "card-front-04") {
            frames.append(frontDefault)
        }
        
        let duration: TimeInterval = 0.6
        cardImageView.animationImages = frames
        cardImageView.animationDuration = duration
        cardImageView.animationRepeatCount = 1
        cardImageView.image = UIImage(named: "card-front-04") // ค้างการ์ดหน้า 04 หลังเล่นจบ
        cardImageView.startAnimating()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            guard let self = self else { return }
            
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            
            // สุ่มข้อความมาแสดง (เปลี่ยนเป็นดึงจาก SQLite lkfu.db ได้ตรงนี้)
            if let randomItem = self.sampleFacts.randomElement() {
                self.resultTitleLabel.text = randomItem.title
                self.resultDetailLabel.text = randomItem.detail
            }
            
            self.resultTitleLabel.isHidden = false
            self.resultDetailLabel.isHidden = false
            self.hintLabel.text = "แตะที่ไพ่เพื่อสุ่มต่อ"
            
            // เปิดให้กดไพ่ซ้ำเพื่อเล่นแอนิเมชันและสุ่มรอบถัดไปได้ทันที
            self.cardImageView.isUserInteractionEnabled = true
        }
    }
}

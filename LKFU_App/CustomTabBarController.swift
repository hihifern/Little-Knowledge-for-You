//
//  CustomTabBarController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 2/12/26.
//

import UIKit

class CustomTabBarController: UITabBarController {

    private let middleButton = UIButton()
    private let floatingBgLayer = CAShapeLayer()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupFloatingTabBar()
        setupMiddleButton()
    }

    // ทำให้พื้นหลังเดิมโปร่งใส เพื่อให้เลเยอร์แคปซูลมนๆ แสดงผลแทน
    private func setupFloatingTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }

    // วาดกรอบแคปซูลลอยๆ มนๆ สี #DAFE4B
    private func updateFloatingBackground() {
        let barColor = UIColor(red: 218/255.0, green: 254/255.0, blue: 75/255.0, alpha: 1.0) // #DAFE4B
        
        // ระยะห่างจากขอบซ้าย-ขวา และความสูงของตัวแคปซูล (ปรับให้พอดีกับทรงแคปซูลเดิม)
        let horizontalMargin: CGFloat = 16
        let capsuleHeight: CGFloat = 64
        let safeBottom = view.safeAreaInsets.bottom
        let yPosition = tabBar.bounds.height - safeBottom - capsuleHeight + 4
        
        let capsuleRect = CGRect(
            x: horizontalMargin,
            y: max(0, yPosition),
            width: tabBar.bounds.width - (horizontalMargin * 2),
            height: capsuleHeight
        )
        
        let path = UIBezierPath(roundedRect: capsuleRect, cornerRadius: capsuleHeight / 2)
        floatingBgLayer.path = path.cgPath
        floatingBgLayer.fillColor = barColor.cgColor
        
        // ใส่เงาบางๆ ให้ดูลอยมีมิติเหมือนของเดิม
        floatingBgLayer.shadowColor = UIColor.black.cgColor
        floatingBgLayer.shadowOpacity = 0.08
        floatingBgLayer.shadowOffset = CGSize(width: 0, height: 2)
        floatingBgLayer.shadowRadius = 8
        
        if floatingBgLayer.superlayer == nil {
            tabBar.layer.insertSublayer(floatingBgLayer, at: 0)
        }
    }

    private func setupMiddleButton() {
        let buttonSize: CGFloat = 64
        middleButton.frame = CGRect(
            x: (tabBar.bounds.width / 2) - (buttonSize / 2),
            y: -18,
            width: buttonSize,
            height: buttonSize
        )

        let highlightColor = UIColor(red: 218/255.0, green: 254/255.0, blue: 75/255.0, alpha: 1.0)
        middleButton.backgroundColor = highlightColor
        
        middleButton.layer.cornerRadius = buttonSize / 2
        middleButton.layer.borderWidth = 4
        middleButton.layer.borderColor = UIColor.white.cgColor
        middleButton.layer.shadowColor = UIColor.black.cgColor
        middleButton.layer.shadowOpacity = 0.2
        middleButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        middleButton.layer.shadowRadius = 4

        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
        let icon = UIImage(systemName: "lightbulb.fill", withConfiguration: config)
        middleButton.setImage(icon, for: .normal)
        middleButton.tintColor = .black

        middleButton.addTarget(self, action: #selector(middleButtonTapped), for: .touchUpInside)

        tabBar.addSubview(middleButton)
        tabBar.bringSubviewToFront(middleButton)
    }

    @objc private func middleButtonTapped() {
        // สำหรับ 5 แท็บ: 0=ซ้ายสุด, 1=ซ้ายรอง, 2=กลาง (ปุ่มใหญ่), 3=ขวารอง, 4=ขวาสุด
        selectedIndex = 2
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateFloatingBackground()
        
        let buttonSize: CGFloat = 64
        middleButton.frame.origin.x = (tabBar.bounds.width / 2) - (buttonSize / 2)
        tabBar.bringSubviewToFront(middleButton)
    }
}

class CustomTabBar: UITabBar {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !clipsToBounds && !isHidden && alpha > 0 else { return nil }
        for member in subviews.reversed() {
            let subPoint = member.convert(point, from: self)
            if let result = member.hitTest(subPoint, with: event) {
                return result
            }
        }
        return super.hitTest(point, with: event)
    }
}

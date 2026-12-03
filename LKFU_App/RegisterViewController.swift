//
//  RegisterViewController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import UIKit
import SQLite

class RegisterViewController: UIViewController {

    // เชื่อม Outlet จากหน้า Register ใน Storyboard
    @IBOutlet weak var textUsername: UITextField!
    @IBOutlet weak var textEmail: UITextField!
    @IBOutlet weak var textPassword: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        view.addGestureRecognizer(tap)
    }

    @IBAction func btnCreateAccount(_ sender: Any) {
        let username = (textUsername.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let email = (textEmail.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = textPassword.text ?? ""

        guard !username.isEmpty, !email.isEmpty, !password.isEmpty else {
            showAlert(title: "ERROR", message: "กรุณากรอกข้อมูลให้ครบทุกช่อง")
            return
        }

        registerNewUser(username: username, email: email, password: password)
    }

    private func registerNewUser(username: String, email: String, password: String) {
        do {
            let db = try AppDatabase.shared.open()
            let users = Table("Users")
            let usernameCol = SQLite.Expression<String>("username")
            let emailCol = SQLite.Expression<String>("email")
            let passwordCol = SQLite.Expression<String>("password")
            let profileImgCol = SQLite.Expression<String>("profile_image")

            // เช็กว่าอีเมลซ้ำหรือไม่
            if try db.pluck(users.filter(emailCol == email)) != nil {
                showAlert(title: "ERROR", message: "อีเมลนี้ถูกใช้งานแล้ว")
                return
            }

            // เพิ่มผู้ใช้ใหม่ลงตาราง Users
            let newUserID = try db.run(users.insert(
                usernameCol <- username,
                emailCol <- email,
                passwordCol <- password,
                profileImgCol <- "avatar_default"
            ))

            // สร้างเหรียญ Achievement เริ่มต้น (สถานะ 'f') ให้ผู้ใช้ใหม่
            let achievements = Table("Achievements")
            let achUserId = SQLite.Expression<Int64>("user_id")
            let achTitle = SQLite.Expression<String>("title")
            let achImg = SQLite.Expression<String>("image_name")
            let achStatus = SQLite.Expression<String>("status")

            let defaultBadges = [
                ("First Step", "badge_1"),
                ("Random Explorer", "badge_2"),
                ("Knowledge Collector", "badge_3"),
                ("Category Master", "badge_4")
            ]

            for badge in defaultBadges {
                try db.run(achievements.insert(
                    achUserId <- newUserID,
                    achTitle <- badge.0,
                    achImg <- badge.1,
                    achStatus <- "f"
                ))
            }

            // สมัครสำเร็จ แจ้งเตือนและกลับไปหน้า Login (หรือเข้าแอปทันที)
            let alert = UIAlertController(title: "สำเร็จ", message: "สร้างบัญชีเรียบร้อยแล้ว กรุณาเข้าสู่ระบบ", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.dismiss(animated: true)
            })
            present(alert, animated: true)

        } catch {
            showAlert(title: "ERROR", message: error.localizedDescription)
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .cancel))
        present(alert, animated: true)
    }
}

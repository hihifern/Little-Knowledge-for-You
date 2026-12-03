//
//  LoginViewController.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import UIKit
import SQLite

class LoginViewController: UIViewController {

    // เชื่อม Outlet จากช่องกรอก Email และ Password ในหน้า Login ของ Storyboard
    @IBOutlet weak var textEmail: UITextField!
    @IBOutlet weak var textPassword: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        // ซ่อนคีย์บอร์ดเมื่อแตะพื้นที่ว่าง
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        view.addGestureRecognizer(tap)
    }

    @IBAction func btnSignin(_ sender: Any) {
        let emailInput = (textEmail.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let passInput = textPassword.text ?? ""

        guard !emailInput.isEmpty, !passInput.isEmpty else {
            alertWithTitle(title: "ERROR", message: "กรุณากรอกอีเมลและรหัสผ่านให้ครบถ้วน")
            return
        }

        verifyUser(email: emailInput, password: passInput)
    }

    private func verifyUser(email: String, password: String) {
        do {
            let db = try AppDatabase.shared.open()
            let users = Table("Users")
            let userIdCol = SQLite.Expression<Int64>("user_id")
            let usernameCol = SQLite.Expression<String>("username")
            let emailCol = SQLite.Expression<String>("email")
            let passwordCol = SQLite.Expression<String>("password")
            let profileImgCol = SQLite.Expression<String?>("profile_image")

            // ค้นหาผู้ใช้จาก Email
            guard let user = try db.pluck(users.filter(emailCol == email)) else {
                alertWithTitle(title: "ERROR", message: "ไม่พบอีเมลนี้ในระบบ")
                return
            }

            // ตรวจสอบรหัสผ่าน
            guard user[passwordCol] == password else {
                alertWithTitle(title: "ERROR", message: "รหัสผ่านไม่ถูกต้อง")
                return
            }

            // บันทึกสถานะผู้ใช้ลง UserDefaults เพื่อนำไปใช้ในหน้า Account / Favourite
            let savedData: [String: Any] = [
                "user_id": user[userIdCol],
                "username": user[usernameCol],
                "email": user[emailCol],
                "profile_image": user[profileImgCol] ?? "avatar_default"
            ]
            UserDefaults.standard.set(savedData, forKey: "currentUser")

            // เปลี่ยนหน้าไปยัง Tab Bar หลัก (ตั้ง Storyboard ID ของ CustomTabBarController เป็น "MainTabBar")
            if let mainTab = storyboard?.instantiateViewController(withIdentifier: "MainTabBar") {
                view.window?.rootViewController = mainTab
            }

        } catch {
            alertWithTitle(title: "ERROR", message: error.localizedDescription)
        }
    }

    private func alertWithTitle(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let action = UIAlertAction(title: "OK", style: .cancel) { _ in
            if title == "ERROR" {
                self.textPassword.becomeFirstResponder()
            }
        }
        alert.addAction(action)
        present(alert, animated: true)
    }
}

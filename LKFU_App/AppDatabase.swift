//
//  AppDatabase.swift
//  LKFU_App
//

import UIKit
import SQLite

final class AppDatabase {
    static let shared = AppDatabase()
    private init() {}
    
    private func databaseURL() throws -> URL {
        let fileManager = FileManager.default
        let docsURL = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let dbURL = docsURL.appendingPathComponent("LKFU.db")
        
        if !fileManager.fileExists(atPath: dbURL.path) {
            if let bundleURL = Bundle.main.url(forResource: "LKFU", withExtension: "db") {
                try fileManager.copyItem(at: bundleURL, to: dbURL)
            } else {
                throw NSError(domain: "AppDatabase", code: 404, userInfo: [NSLocalizedDescriptionKey: "ไม่พบไฟล์ LKFU.db ในโปรเจค"])
            }
        }
        return dbURL
    }
    
    func open() throws -> Connection {
        let url = try databaseURL()
        return try Connection(url.path)
    }
}

// MARK: - Data Models
struct FactItem {
    let rowID: String
    let categoryTable: String
    let heading: String
    let subtext: String
    let imageName: String
    let videoURL: String
    
    init(rowID: String, categoryTable: String, heading: String, subtext: String, imageName: String = "", videoURL: String = "") {
        self.rowID = rowID
        self.categoryTable = categoryTable
        self.heading = heading
        self.subtext = subtext
        self.imageName = (imageName as NSString).deletingPathExtension
        self.videoURL = videoURL
    }
}

struct AchievementItem {
    let achID: Int64
    let title: String
    let imageName: String
    let isUnlocked: Bool
}

// MARK: - Database Queries
extension AppDatabase {
    
    func checkAndUnlockAchievement(title: String, on viewController: UIViewController) {
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        
        do {
            let db = try open()
            let achievements = Table("Achievements")
            let achIdCol = SQLite.Expression<Int64>("ach_id")
            let userCol = SQLite.Expression<Int64>("user_id")
            let titleCol = SQLite.Expression<String>("title")
            let statusCol = SQLite.Expression<String>("status")
            
            let query = achievements.filter(userCol == userID && titleCol == title && statusCol == "f")
            if let row = try db.pluck(query) {
                try db.run(achievements.filter(achIdCol == row[achIdCol]).update(statusCol <- "t"))
                
                DispatchQueue.main.async {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    let alert = UIAlertController(
                        title: "🎉 ปลดล็อกเหรียญรางวัล!",
                        message: "คุณได้รับเหรียญ \"\(title)\"\nตรวจสอบได้ที่หน้า Account",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "ตลก", style: .default))
                    viewController.present(alert, animated: true)
                }
            }
        } catch {
            print("Error checkAndUnlockAchievement: \(error)")
        }
    }

    func countFavourites() -> Int {
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        do {
            let db = try open()
            let favs = Table("Favourites")
            let userCol = SQLite.Expression<Int64>("user_id")
            return try db.scalar(favs.filter(userCol == userID).count)
        } catch {
            return 0
        }
    }
    
    func fetchUser(userID: Int64) -> (username: String, email: String, profileImage: String)? {
        do {
            let db = try open()
            let users = Table("Users")
            let idCol = SQLite.Expression<Int64>("user_id")
            let nameCol = SQLite.Expression<String>("username")
            let emailCol = SQLite.Expression<String>("email")
            let imgCol = SQLite.Expression<String?>("profile_image")
            
            if let row = try db.pluck(users.filter(idCol == userID)) {
                return (row[nameCol], row[emailCol], row[imgCol] ?? "avatar_default")
            }
        } catch {
            print("Error fetchUser: \(error)")
        }
        return nil
    }
    
    func tableInfo(for categoryID: Int) -> (tableName: String, rowColName: String) {
        switch categoryID {
        case 1: return ("generals", "gen_row")
        case 2: return ("geographyz", "geo_row")
        case 3: return ("historyz", "his_row")
        case 4: return ("languagez", "lan_row")
        case 5: return ("sciencez", "sci_row")
        case 6: return ("strange_facts", "sta_row")
        default: return ("generals", "gen_row")
        }
    }
    
    func fetchFacts(categoryID: Int) -> [FactItem] {
        var results: [FactItem] = []
        let info = tableInfo(for: categoryID)
        do {
            let db = try open()
            let table = Table(info.tableName)
            let rowCol = SQLite.Expression<String>(info.rowColName)
            let headingCol = SQLite.Expression<String>("heading")
            let subtextCol = SQLite.Expression<String>("subtext")
            let imgCol = SQLite.Expression<String?>("add_image")
            let videoCol = SQLite.Expression<String?>("video_url")
            
            for row in try db.prepare(table) {
                results.append(FactItem(
                    rowID: row[rowCol],
                    categoryTable: info.tableName,
                    heading: row[headingCol],
                    subtext: row[subtextCol],
                    imageName: row[imgCol] ?? "",
                    videoURL: row[videoCol] ?? ""
                ))
            }
        } catch {
            print("Error fetchFacts: \(error)")
        }
        return results
    }
    
    func fetchAllFactsFromAllCategories() -> [FactItem] {
        var allFacts: [FactItem] = []
        for categoryID in 1...6 {
            allFacts.append(contentsOf: fetchFacts(categoryID: categoryID))
        }
        return allFacts
    }
    
    func isFavourite(factRowID: String) -> Bool {
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        do {
            let db = try open()
            let favs = Table("Favourites")
            let userCol = SQLite.Expression<Int64>("user_id")
            let rowCol = SQLite.Expression<String>("fact_row_id")
            return try db.pluck(favs.filter(userCol == userID && rowCol == factRowID)) != nil
        } catch {
            return false
        }
    }
    
    @discardableResult
    func toggleFavourite(fact: FactItem) -> Bool {
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        do {
            let db = try open()
            let favs = Table("Favourites")
            let userCol = SQLite.Expression<Int64>("user_id")
            let rowCol = SQLite.Expression<String>("fact_row_id")
            let tableCol = SQLite.Expression<String>("category_table")
            
            let target = favs.filter(userCol == userID && rowCol == fact.rowID)
            if try db.pluck(target) != nil {
                try db.run(target.delete())
                return false
            } else {
                try db.run(favs.insert(userCol <- userID, rowCol <- fact.rowID, tableCol <- fact.categoryTable))
                return true
            }
        } catch {
            return false
        }
    }
    
    func fetchAllFavourites() -> [FactItem] {
        var results: [FactItem] = []
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        
        let rowColMap: [String: String] = [
            "generals": "gen_row",
            "geographyz": "geo_row",
            "historyz": "his_row",
            "languagez": "lan_row",
            "sciencez": "sci_row",
            "strange_facts": "sta_row"
        ]
        
        do {
            let db = try open()
            let favs = Table("Favourites")
            let favIdCol = SQLite.Expression<Int64>("fav_id")
            let userCol = SQLite.Expression<Int64>("user_id")
            let rowIdCol = SQLite.Expression<String>("fact_row_id")
            let tableCol = SQLite.Expression<String>("category_table")
            
            for favRow in try db.prepare(favs.filter(userCol == userID).order(favIdCol.desc)) {
                let targetRowID = favRow[rowIdCol]
                let targetTable = favRow[tableCol]
                guard let pkColName = rowColMap[targetTable] else { continue }
                
                let catTable = Table(targetTable)
                let pkCol = SQLite.Expression<String>(pkColName)
                let headingCol = SQLite.Expression<String>("heading")
                let subtextCol = SQLite.Expression<String>("subtext")
                let imgCol = SQLite.Expression<String?>("add_image")
                let videoCol = SQLite.Expression<String?>("video_url")
                
                if let factRow = try db.pluck(catTable.filter(pkCol == targetRowID)) {
                    results.append(FactItem(
                        rowID: targetRowID,
                        categoryTable: targetTable,
                        heading: factRow[headingCol],
                        subtext: factRow[subtextCol],
                        imageName: factRow[imgCol] ?? "",
                        videoURL: factRow[videoCol] ?? ""
                    ))
                }
            }
        } catch {
            print("Error fetchAllFavourites: \(error)")
        }
        return results
    }
    
    func fetchAchievements() -> [AchievementItem] {
        var results: [AchievementItem] = []
        let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1
        
        do {
            let db = try open()
            let achievements = Table("Achievements")
            let achIdCol = SQLite.Expression<Int64>("ach_id")
            let userCol = SQLite.Expression<Int64>("user_id")
            let titleCol = SQLite.Expression<String>("title")
            let imgCol = SQLite.Expression<String>("image_name")
            let statusCol = SQLite.Expression<String>("status")
            
            for row in try db.prepare(achievements.filter(userCol == userID).order(achIdCol.asc)) {
                let unlocked = (row[statusCol].lowercased() == "t")
                results.append(AchievementItem(
                    achID: row[achIdCol],
                    title: row[titleCol],
                    imageName: row[imgCol],
                    isUnlocked: unlocked
                ))
            }
        } catch {
            print("Error fetchAchievements: \(error)")
        }
        return results
    }
    
    func unlockAchievement(achID: Int64) {
        do {
            let db = try open()
            let achievements = Table("Achievements")
            let achIdCol = SQLite.Expression<Int64>("ach_id")
            let statusCol = SQLite.Expression<String>("status")
            
            try db.run(achievements.filter(achIdCol == achID).update(statusCol <- "t"))
        } catch {
            print("Error unlockAchievement: \(error)")
        }
    }
}

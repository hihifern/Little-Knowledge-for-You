//
//  AppDatabase.swift
//  LKFU_App
//
//  Created by Chayaporn Jumbairak on 3/12/26.
//

import Foundation
import SQLite

final class AppDatabase {
    static let shared = AppDatabase()
    private init() {}

    // คัดลอก lkfu.db จาก Bundle ไปยัง Documents เพื่อให้อ่านและเขียน (Register/Favourite) ได้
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

struct FactItem {
    let rowID: String
    let categoryTable: String
    let heading: String
    let subtext: String
}

extension AppDatabase {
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
    
    // ดึงเกร็ดความรู้ทั้งหมดจากทุกหมวดหมู่ (รวม 30 ข้อ) เพื่อใช้ในหน้า Random
        func fetchAllFactsFromAllCategories() -> [FactItem] {
            var allFacts: [FactItem] = []
            for categoryID in 1...6 {
                allFacts.append(contentsOf: fetchFacts(categoryID: categoryID))
            }
            return allFacts
        }
    
    // ดึงเกร็ดความรู้ทั้งหมดที่ User ปัจจุบันกดหัวใจไว้ในตาราง Favourites
        func fetchAllFavourites() -> [FactItem] {
            var results: [FactItem] = []
            let userID = (UserDefaults.standard.dictionary(forKey: "currentUser")?["user_id"] as? Int64) ?? 1

            // แมปชื่อตาราง -> ชื่อคอลัมน์รหัสแถว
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

                // ดึงรายการล่าสุดขึ้นก่อน
                for favRow in try db.prepare(favs.filter(userCol == userID).order(favIdCol.desc)) {
                    let targetRowID = favRow[rowIdCol]
                    let targetTable = favRow[tableCol]
                    guard let pkColName = rowColMap[targetTable] else { continue }

                    let catTable = Table(targetTable)
                    let pkCol = SQLite.Expression<String>(pkColName)
                    let headingCol = SQLite.Expression<String>("heading")
                    let subtextCol = SQLite.Expression<String>("subtext")

                    if let factRow = try db.pluck(catTable.filter(pkCol == targetRowID)) {
                        results.append(FactItem(
                            rowID: targetRowID,
                            categoryTable: targetTable,
                            heading: factRow[headingCol],
                            subtext: factRow[subtextCol]
                        ))
                    }
                }
            } catch {
                print("Error fetchAllFavourites: \(error)")
            }
            return results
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

            for row in try db.prepare(table) {
                results.append(FactItem(
                    rowID: row[rowCol],
                    categoryTable: info.tableName,
                    heading: row[headingCol],
                    subtext: row[subtextCol]
                ))
            }
        } catch {
            print("Error fetchFacts: \(error)")
        }
        return results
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
}

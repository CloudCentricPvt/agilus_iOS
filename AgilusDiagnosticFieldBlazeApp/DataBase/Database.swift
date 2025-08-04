//
//  Database.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 14/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation
import SQLite
//import SQLite3

class Database {
    static var db: Connection?
    static var databaseConnection: OpaquePointer? {
        guard let db = db else { return nil }
        return db.handle
    }
    
    class func createDatabase() {
        do {
            db = try Connection(getDBPath())
            db?.busyTimeout = 5
            db?.busyHandler({ _ in return true })
            print("✅ DB Opened at path: \(getDBPath())")

            let todaysVisitsTable = TodaysVisitsTable()
            todaysVisitsTable.createTable()
            let customerTable = CustomerTable()
            customerTable.createTable()
        } catch {
            print("❌ Failed to open database: \(error.localizedDescription)")
        }
    }
    
    class func getDBPath() -> String {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentDirectory = paths[0]
        return "\(documentDirectory)/FieldBlazePharma.sqlite3"
    }
    
    class func columnExists(in table: String, column: String) -> Bool {
        guard let db = db else { return false }
        
        do {
            let pragma = try db.prepare("PRAGMA table_info(\(table))")
            for row in pragma {
                if let colName = row[1] as? String, colName == column {
                    return true
                }
            }
        } catch {
            print("❌ Error checking column existence: \(error)")
        }
        return false
    }
    
    class func deleteTable(named table: String) {
        guard let db = db else { return }
        do {
            try db.run("DELETE FROM \(table)")
            print("🧹 Cleared table \(table)")
        } catch {
            print("❌ Failed to delete table: \(error)")
        }
    }
    
    class func alterTable(tableName: String, dictArray: [[String: String]]) {
        guard let db = db else { return }
        
        for columnDict in dictArray {
            guard let column = columnDict["column"], let defaultValue = columnDict["defaultValue"] else { continue }
            
            if !columnExists(in: tableName, column: column) {
                let alterSQL = "ALTER TABLE \(tableName) ADD COLUMN \(column) TEXT DEFAULT '\(defaultValue)'"
                do {
                    try db.run(alterSQL)
                    print("✅ Added column \(column) to \(tableName)")
                } catch {
                    print("❌ Error altering table: \(error)")
                }
            } else {
                print("ℹ️ Column '\(column)' already exists in '\(tableName)'")
            }
        }
    }
}

import Foundation
import SQLite

class TodaysVisitsTable: Database {
    
    func createTable() {
        guard let db = Database.db else { return }
        do {
            try db.run("""
            CREATE TABLE IF NOT EXISTS TodaysVisitsTable (
                localId INTEGER PRIMARY KEY AUTOINCREMENT,
                visitAttrType TEXT,
                visitAttrURL  TEXT,
                accountName TEXT,
                id TEXT UNIQUE,
                plannedStartDate TEXT,
                actualStartTime  TEXT,
                plannedStartTime TEXT,
                plannedEndTime   TEXT,
                status           TEXT,
                comments         TEXT,
                checkedInLatitude   REAL,
                checkedInLongitude  REAL,
                checkedOutLatitude  REAL,
                checkedOutLongitude REAL,
                date TEXT,
                approvalStatus TEXT,
                name TEXT,
                location TEXT,
                workingWithName TEXT,
                ownerId TEXT,
                accountAttrType   TEXT,
                accountAttrURL    TEXT,
                accountNameNested TEXT,
                accountId         TEXT,
                accountType       TEXT,
                accountEmail      TEXT,
                accountMobile     TEXT,
                accountDoctorCode TEXT,
                billingStreet     TEXT,
                billingCity       TEXT,
                billingState      TEXT,
                billingCountry    TEXT,
                billingPostalCode TEXT
                /* ✅ Do NOT add new columns here, use ALTER TABLE */
            );
            """)
            print("✅ TodaysVisitsTable ready")

            // ✅ Migrate to add missing columns
            try db.run("ALTER TABLE TodaysVisitsTable ADD COLUMN accountLatitude REAL")
            try db.run("ALTER TABLE TodaysVisitsTable ADD COLUMN accountLongitude REAL")

        } catch {
            let errorMessage = String(describing: error)
            if errorMessage.contains("duplicate column name") {
                print("⚠️ Column already exists, skipping migration.")
            } else {
                print("❌ Migration failed: \(errorMessage)")
            }
        } 
    }
    
    func saveVisit(_ v: TodaysVisit) {
        guard let db = Database.db else { return }
        
        let sql = """
        INSERT OR REPLACE INTO TodaysVisitsTable (
            visitAttrType, visitAttrURL, accountName, id, plannedStartDate,
            actualStartTime, plannedStartTime, plannedEndTime, status, comments,
            checkedInLatitude, checkedInLongitude, checkedOutLatitude, checkedOutLongitude,
            date, approvalStatus, name, location, workingWithName, ownerId,
            accountAttrType, accountAttrURL, accountNameNested, accountId,
            accountType, accountEmail, accountMobile, accountDoctorCode,
            billingStreet, billingCity, billingState, billingCountry, billingPostalCode,
            accountLatitude, accountLongitude) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
        """
        
        func toNumber(_ d: Double?) -> Double? {
            return d
        }
        let values: [Binding?] = [
            v.attributes?.type,
            v.attributes?.url,
            v.accountName,
            v.id,
            v.plannedStartDate,
            v.actualStartTime,
            v.plannedStartTime,
            v.plannedEndTime,
            v.status,
            v.comments,
            toNumber(v.checkedInLatitude),
            toNumber(v.checkedInLongitude),
            toNumber(v.checkedOutLatitude),
            toNumber(v.checkedOutLongitude),
            v.date,
            v.approvalStatus,
            v.name,
            v.location,
            v.workingWithName,
            v.ownerId,
            v.account?.attributes?.type,
            v.account?.attributes?.url,
            v.account?.name,
            v.account?.id,
            v.account?.type,
            v.account?.email,
            v.account?.mobileNumber,
            v.account?.doctorCode,
            v.account?.billingStreet,
            v.account?.billingCity,
            v.account?.billingState,
            v.account?.billingCountry,
            v.account?.billingPostalCode,
            v.account?.latitude,
            v.account?.longitude
        ]
        
        do {
            try db.run(sql, values)
            print("✅ Visit saved successfully.")
        } catch {
            print("❌ Failed to save visit: \(error.localizedDescription)")
        }
    }
    
    func getAllVisits() -> [TodaysVisit] { fetchVisits(where: nil) }
    
    func getTodaysVisits() -> [TodaysVisit] {
        let df = DateFormatter()
        df.timeZone = TimeZone(secondsFromGMT: 0)
        df.dateFormat = "yyyy-MM-dd"
        let today = df.string(from: Date())
        
        return fetchVisits(where: "substr(date, 1, 10) = '\(today)'")
    }
    
    private func fetchVisits(where clause: String?) -> [TodaysVisit] {
        guard let db = Database.db else { return [] }
        var visits: [TodaysVisit] = []
        
        let sql = (clause == nil)
        ? "SELECT * FROM TodaysVisitsTable"
        : "SELECT * FROM TodaysVisitsTable WHERE \(clause!)"
        
        do {
            for row in try db.prepare(sql) {
                var dict: [String: Any] = [:]
                
                dict["attributes"] = [
                    "type": row[1] as? String ?? "",
                    "url":  row[2] as? String ?? ""
                ]
                
                dict["AccountName__c"]        = row[3]  as? String
                dict["Id"]                    = row[4]  as? String
                dict["Planned_start_Date__c"] = row[5]  as? String
                dict["Actual_Start_Time__c"]  = row[6]  as? String
                dict["Planned_Start_Time__c"] = row[7]  as? String
                dict["Planned_End_Time__c"]   = row[8]  as? String
                
                dict["Status__c"]   = row[9]  as? String
                dict["Comments__c"] = row[10] as? String
                
                dict["CheckedInLatitude__c"]  = row[11]
                dict["CheckedInLongitude__c"] = row[12]
                dict["CheckedOutLatitude__c"] = row[13]
                dict["CheckedOutLongitude__c"] = row[14]
                
                dict["Date__c"]               = row[15] as? String
                dict["Approval_StatusFor__c"] = row[16] as? String
                dict["Name"]                  = row[17] as? String
                dict["Location__c"]           = row[18] as? String
                dict["Working_With_1_Name__c"]  = row[19] as? String
                dict["OwnerId"]               = row[20] as? String
                
                /* nested Account -------------------------------- */
                var acc: [String: Any] = [:]
                acc["attributes"] = [
                    "type": row[21] as? String ?? "",
                    "url":  row[22] as? String ?? ""
                ]
                acc["Name"]                = row[23] as? String
                acc["Id"]                  = row[24] as? String
                acc["Type__c"]             = row[25] as? String
                acc["Email__c"]            = row[26] as? String
                acc["PH_Mobile_Number__c"] = row[27] as? String
                acc["Doctor_T_code__c"]    = row[28] as? String
                acc["BillingStreet"]       = row[29] as? String
                acc["BillingCity"]         = row[30] as? String
                acc["BillingState"]        = row[31] as? String
                acc["BillingCountry"]      = row[32] as? String
                acc["BillingPostalCode"]   = row[33] as? String
                acc["GeoLocation__Latitude__s"]  = row[34]
                acc["GeoLocation__Longitude__s"] = row[35] 
                
                dict["Account1__r"] = acc
                visits.append(TodaysVisit(dict: dict))
            }
        } catch {
            print("❌ Fetch error: \(error)")
        }
        return visits
    }
    
    func updateVisitCheckIn(id: String, startTime: String, latitude: Double, longitude: Double) -> Bool {
        guard let db = Database.db else { return false }

        let sql = """
            UPDATE TodaysVisitsTable
            SET plannedStartTime = ?, checkedInLatitude = ?, checkedInLongitude = ?
            WHERE accountId = ?
        """

        do {
            try db.run(sql, startTime, latitude, longitude, id)
            print("✅ Visit check-in updated successfully.")
            return true
        } catch {
            print("❌ Failed to update visit check-in: \(error)")
            return false
        }
    }
    
    func updateVisitWorkingWthWhome(
        id: String,
        isWorking: String
    ) -> Bool {
        guard let db = Database.db else { return false }

        let sql = """
            UPDATE TodaysVisitsTable
            SET 
                        workingWithName = ?
            WHERE accountId = ?
        """

        do {
            try db.run(sql, isWorking, id)
            print("✅ Visit check-in + working status updated.")
            return true
        } catch {
            print("❌ Error updating check-in + working: \(error)")
            return false
        }
    }
}

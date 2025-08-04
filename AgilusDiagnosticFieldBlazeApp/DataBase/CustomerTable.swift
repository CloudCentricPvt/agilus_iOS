//
//  CustomerTable.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 21/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation
import SQLite

class CustomerTable: Database {
    
    func createTable() {
        guard let db = Database.db else { return }
        do {
            try db.run("""
                CREATE TABLE IF NOT EXISTS CustomerTable (
                    localId INTEGER PRIMARY KEY AUTOINCREMENT,
                    
                    id TEXT UNIQUE,
                    name TEXT,
                    piVisitPlan TEXT,
                    recordTypeId TEXT,
                    gender TEXT,
                    description TEXT,
                    specialization TEXT,
                    doctorCode TEXT,
                    mobileNumber TEXT,
                    email TEXT,
                    hq TEXT,
                    division TEXT,
                    ownerId TEXT,
                    type TEXT,
                    typeCustom TEXT,
                    phone TEXT,
                    clientCategory TEXT,
                    geolocationLatitude REAL,
                    geolocationLongitude REAL,
                    
                    billingStreet TEXT,
                    billingCity TEXT,
                    billingState TEXT,
                    billingCountry TEXT,
                    billingPostalCode TEXT,
            
                    ownerIdNested TEXT,
                    ownerNameNested TEXT
                );
            """)
            print("✅ CustomerTable ready")
        } catch {
            print("❌ Failed to create CustomerTable: \(error)")
        }
    }
    
    func saveCustomer(_ c: Doctor) {
        guard let db = Database.db else { return }
        
        let sql = """
        INSERT OR REPLACE INTO CustomerTable (
            id, name, piVisitPlan, recordTypeId, gender, description,
            specialization, doctorCode, mobileNumber, email, hq, division,
            ownerId, type, typeCustom, phone, clientCategory, geolocationLatitude, geolocationLongitude,
            billingStreet, billingCity, billingState, billingCountry, billingPostalCode,
            ownerIdNested, ownerNameNested
        ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
        """
        
        let values: [Binding?] = [
            c.id,
            c.name,
            c.piVisitPlan,
            c.recordTypeId,
            c.gender__c,
            c.description,
            c.piSpecilization__c,
            c.doctorTCode__c,
            c.phMobileNumber__c,
            c.email__c,
            c.reHQ__c,
            c.piDivision__c,
            c.ownerId,
            c.type,
            c.type__c,
            c.phone,
            c.piClientCategory__c,
            c.latitude,
            c.longitude,
            c.billingStreet,
            c.billingCity,
            c.billingState,
            c.billingCountry,
            c.billingPostalCode,
            c.owner?.id,
            c.owner?.name
        ]
        
        do {
            try db.run(sql, values)
            print("✅ Customer saved successfully.")
        } catch {
            print("❌ Failed to save customer: \(error.localizedDescription)")
        }
    }
    
    func getAllCustomers() -> [Doctor] {
        guard let db = Database.db else { return [] }
        var customers: [Doctor] = []
        
        do {
            for row in try db.prepare("SELECT * FROM CustomerTable ORDER BY localId DESC") {
                var dict: [String: Any] = [:]
                
                dict["Id"]                   = row[1] as? String
                dict["Name"]                 = row[2] as? String
                dict["PI_Visit_Plan__c"]     = row[3] as? String
                dict["RecordTypeId"]         = row[4] as? String
                dict["Gender__c"]            = row[5] as? String
                dict["Description"]          = row[6] as? String
                dict["PI_Specilization__c"]  = row[7] as? String
                dict["Doctor_T_code__c"]     = row[8] as? String
                dict["PH_Mobile_Number__c"]  = row[9] as? String
                dict["Email__c"]             = row[10] as? String
                dict["RE_HQ__c"]             = row[11] as? String
                dict["PI_Division__c"]       = row[12] as? String
                dict["OwnerId"]              = row[13] as? String
                dict["Type"]                 = row[14] as? String
                dict["Type__c"]              = row[15] as? String
                dict["Phone"]                = row[16] as? String
                dict["PI_Client_Category__c"] = row[17] as? String
                dict["Geolocation__Latitude__s"] = row[18] as? Double
                dict["Geolocation__Longitude__s"] = row[19] as? Double
                dict["BillingStreet"]        = row[20] as? String
                dict["BillingCity"]          = row[21] as? String
                dict["BillingState"]         = row[22] as? String
                dict["BillingCountry"]       = row[23] as? String
                dict["BillingPostalCode"]    = row[24] as? String
                
                dict["Owner.Id"]             = row[25] as? String
                dict["Owner.Name"]           = row[26] as? String
                
                customers.append(Doctor(dict: dict))
            }
        } catch {
            print("❌ Fetch error: \(error)")
        }
        
        return customers
    }
    
    func getCustomerByIdFun(id: String) -> Doctor? {
        guard let db = Database.db else {
            print("🧨 The database just ghosted us.")
            return nil
        }
        
        let customerTable = Table("CustomerTable")
        let localId = SQLite.Expression<String?>("localId")
        
        let id: String = id
        
        do {
            if let row = try db.pluck(customerTable.filter(localId == id)) {
                var dict: [String: Any] = [:]
                dict["Id"]                   = row[Expression<String?>(value: "Id")]
                dict["Name"]                 = row[Expression<String?>(value: "Name")]
                dict["PI_Visit_Plan__c"]     = row[Expression<String?>(value: "PI_Visit_Plan__c")]
                dict["RecordTypeId"]         = row[Expression<String?>(value: "RecordTypeId")]
                dict["Gender__c"]            = row[Expression<String?>(value: "Gender__c")]
                dict["Description"]          = row[Expression<String?>(value: "Description")]
                dict["PI_Specilization__c"]  = row[Expression<String?>(value: "PI_Specilization__c")]
                dict["Doctor_T_code__c"]     = row[Expression<String?>(value: "Doctor_T_code__c")]
                dict["PH_Mobile_Number__c"]  = row[Expression<String?>(value: "PH_Mobile_Number__c")]
                dict["Email__c"]             = row[Expression<String?>(value: "Email__c")]
                dict["RE_HQ__c"]             = row[Expression<String?>(value: "RE_HQ__c")]
                dict["PI_Division__c"]       = row[Expression<String?>(value: "PI_Division__c")]
                dict["OwnerId"]              = row[Expression<String?>(value: "OwnerId")]
                dict["Type"]                 = row[Expression<String?>(value: "Type")]
                dict["Type__c"]              = row[Expression<String?>(value: "Type__c")]
                dict["Phone"]                = row[Expression<String?>(value: "Phone")]
                dict["PI_Client_Category__c"] = row[Expression<String?>(value: "PI_Client_Category__c")]
                dict["Geolocation__Latitude__s"] = row[Expression<String?>(value: "Geolocation__Latitude__s")]
                dict["Geolocation__Longitude__s"] = row[Expression<String?>(value: "Geolocation__Longitude__s")]
                dict["BillingStreet"]        = row[Expression<String?>(value: "BillingStreet")]
                dict["BillingCity"]          = row[Expression<String?>(value: "BillingCity")]
                dict["BillingState"]         = row[Expression<String?>(value: "BillingState")]
                dict["BillingCountry"]       = row[Expression<String?>(value: "BillingCountry")]
                dict["BillingPostalCode"]    = row[Expression<String?>(value: "BillingPostalCode")]
                dict["Owner.Id"]             = row[Expression<String?>(value: "Owner.Id")]
                dict["Owner.Name"]           = row[Expression<String?>(value: "Owner.Name")]
                
                print("🎯 Customer found successfully — mission accomplished!")
                return Doctor(dict: dict)
            }
        } catch {
            print("DB Error: \(error)")
        }
        return nil
    }
}

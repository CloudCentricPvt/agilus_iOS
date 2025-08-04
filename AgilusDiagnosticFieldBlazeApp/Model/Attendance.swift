//
//  Attendance.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 28/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct Attendance {
    var id: String
    var name: String
    var punchInTime: String?   // Keep as optional String (parsed later if needed)
    var punchOutTime: String?  // Optional String
    var date: String?          // Optional date string
    var totalHours: Double     // Default 0.0
    var travel: Double         // Default 0.0
    var planVisit: Double      // Default 0.0
    var actualVisits: Double   // Default 0.0
    var attribute: Attributes?

    struct Attributes {
        var type: String
        var url: String

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? ""
            self.url = dict["url"] as? String ?? ""
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? ""
        self.name = dict["Name"] as? String ?? ""
        
        self.punchInTime = dict["PunchInTime__c"] as? String
        self.punchOutTime = dict["PunchOutTime__c"] as? String
        self.date = dict["Date__c"] as? String
        
        self.totalHours = dict["TotalHours__c"] as? Double ?? 0.0
        self.travel = dict["Travel__c"] as? Double ?? 0.0
        self.planVisit = dict["Plan_Visit__c"] as? Double ?? 0.0
        self.actualVisits = dict["Actual_Visits__c"] as? Double ?? 0.0

        // ✅ Attributes object
        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attrDict)
        }
    }
    
    
}

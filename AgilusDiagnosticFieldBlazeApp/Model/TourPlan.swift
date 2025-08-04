//
//  TourPlan.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 03/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct TourPlan {
    var id: String?
    var name: String?
    var startDate: String?
    var endDate: String?
    var approvalStatus: String?
    var CreatedDate: String?
    var attributes: Attributes?

    struct Attributes {
        var type: String?
        var url: String?
        
        init(dict: [String: Any]) {
            self.type = dict["type"] as? String
            self.url = dict["url"] as? String
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String
        self.name = dict["Name"] as? String
        self.startDate = dict["Visit_Plan_Start_Date__c"] as? String
        self.endDate = dict["Visit_Plan_End_Date__c"] as? String
        self.approvalStatus = dict["Approval_Status__c"] as? String
        self.CreatedDate = dict["CreatedDate"] as? String
        
        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attrDict)
        }
    }
}

struct VisitModel {
    var id: String?
    var name: String?
    var status: String?
    var date: String?
    var createdDate: String?
    var ownerId: String?
    var visitPlan: VisitPlanRef?
    var account: Account?
    var participant: User?

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String
        self.name = dict["Name"] as? String
        self.status = dict["Status__c"] as? String
        self.date = dict["Date__c"] as? String
        self.createdDate = dict["CreatedDate"] as? String
        self.ownerId = dict["OwnerId"] as? String

        if let planDict = dict["Visit_Plans__r"] as? [String: Any] {
            self.visitPlan = VisitPlanRef(dict: planDict)
        }

        if let accDict = dict["Account1__r"] as? [String: Any] {
            self.account = Account(dict: accDict)
        }

        if let userDict = dict["Visit_Participant_1__r"] as? [String: Any] {
            self.participant = User(dict: userDict)
        }
    }

    struct VisitPlanRef {
        var id: String?
        var name: String?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.name = dict["Name"] as? String
        }
    }

    struct Account {
        var id: String?
        var name: String?
        var type: String?
        var specialization: String?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.name = dict["Name"] as? String
            self.type = dict["Type__c"] as? String
            self.specialization = dict["PI_Specilization__c"] as? String
        }
    }

    struct User {
        var id: String?
        var name: String?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.name = dict["Name"] as? String
        }
    }
}

struct TodaysVisit {
    
    struct APIAttributes {
        var type: String?
        var url: String?
        
        init(dict: [String: Any]) {
            self.type = dict["type"] as? String
            self.url  = dict["url"]  as? String
        }
    }
    
    struct Account {
        var attributes: APIAttributes?
        var localId: String?
        var id: String?
        var name: String?
        var type: String?
        var email: String?
        var mobileNumber: String?
        var doctorCode: String?
        
        var billingStreet: String?
        var billingCity: String?
        var billingState: String?
        var billingCountry: String?
        var billingPostalCode: String?
        
        // ✅ Added geolocation fields
        var latitude: Double?
        var longitude: Double?
        
        init(dict: [String: Any]) {
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = APIAttributes(dict: attr)
            }
            
            self.id           = dict["Id"]                    as? String
            self.name         = dict["Name"]                  as? String
            self.type         = dict["Type__c"]               as? String
            self.email        = dict["Email__c"]              as? String
            self.mobileNumber = dict["PH_Mobile_Number__c"]   as? String
            self.doctorCode   = dict["Doctor_T_code__c"]      as? String
            
            self.billingStreet     = dict["BillingStreet"]     as? String
            self.billingCity       = dict["BillingCity"]       as? String
            self.billingState      = dict["BillingState"]      as? String
            self.billingCountry    = dict["BillingCountry"]    as? String
            self.billingPostalCode = dict["BillingPostalCode"] as? String
            
            // ✅ Assigning geolocation from response
            self.latitude  = dict["GeoLocation__Latitude__s"]  as? Double
            self.longitude = dict["GeoLocation__Longitude__s"] as? Double
        }
    }
    
    // MARK: Stored properties
    var attributes: APIAttributes?
    
    var id: String?
    var accountName: String?
    var account: Account?
    
    var plannedStartDate: String?
    var actualStartTime: String?
    var plannedStartTime: String?
    var plannedEndTime: String?
    
    var status: String?
    var comments: String?
    
    var checkedInLatitude: Double?
    var checkedInLongitude: Double?
    var checkedOutLatitude: Double?
    var checkedOutLongitude: Double?
    
    var date: String?
    var approvalStatus: String?
    var name: String?
    var location: String?
    var workingWithName: String?
    var ownerId: String?
    
    init(dict: [String: Any]) {
        if let attr = dict["attributes"] as? [String: Any] {
            self.attributes = APIAttributes(dict: attr)
        }
        
        self.id            = dict["Id"]                as? String ?? EMPTY
        self.accountName   = dict["AccountName__c"]    as? String ?? EMPTY
        
        if let accDict = dict["Account1__r"] as? [String: Any] {
            self.account = Account(dict: accDict)
        }
        
        self.plannedStartDate = dict["Planned_start_Date__c"] as? String ?? EMPTY
        self.actualStartTime  = dict["Actual_Start_Time__c"]  as? String ?? EMPTY
        self.plannedStartTime = dict["Planned_Start_Time__c"] as? String ?? EMPTY
        self.plannedEndTime   = dict["Planned_End_Time__c"]   as? String ?? EMPTY
        
        self.status    = dict["Status__c"]    as? String ?? EMPTY
        self.comments  = dict["Comments__c"]  as? String ?? EMPTY
        
        self.checkedInLatitude   = dict["CheckedInLatitude__c"]  as? Double
        self.checkedInLongitude  = dict["CheckedInLongitude__c"] as? Double
        self.checkedOutLatitude  = dict["CheckedOutLatitude__c"] as? Double
        self.checkedOutLongitude = dict["CheckedOutLongitude__c"] as? Double
        
        self.date            = dict["Date__c"]              as? String ?? EMPTY
        self.approvalStatus  = dict["Approval_StatusFor__c"] as? String ?? EMPTY
        self.name            = dict["Name"]                 as? String ?? EMPTY
        self.location        = dict["Location__c"]          as? String ?? EMPTY
        self.workingWithName = dict["Working_With_1_Name__c"] as? String ?? EMPTY
        self.ownerId         = dict["OwnerId"]              as? String ?? EMPTY
    }
}

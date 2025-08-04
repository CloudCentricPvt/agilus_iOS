//
//  Doctor.swift
//  FieldBlaze
//
//  Created by Sakshi on 20/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Doctor {
    var attributes: Attributes?
    var id: String?
    var name: String?
    var piVisitPlan: String?
    var recordTypeId: String?
    var gender__c: String?
    var description: String?
    var piSpecilization__c: String?
    var doctorTCode__c: String?
    var phMobileNumber__c: String?
    var email__c: String?
    var reHQ__c: String?
    var piDivision__c: String?
    var ownerId: String?
    var type: String?
    var type__c: String?
    var phone: String?
    var piClientCategory__c: String?
    var Client_Code__c: String?
    
    var billingStreet: String?
    var billingCity: String?
    var billingState: String?
    var billingCountry: String?
    var billingPostalCode: String?
    
    var latitude: Double?
    var longitude: Double?
    
    var owner: Owner?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]?) {
            self.type = dict?["type"] as? String
            self.url = dict?["url"] as? String
        }
    }

    struct Owner {
        var attributes: Attributes?
        var id: String?
        var name: String?

        init(dict: [String: Any]?) {
            self.attributes = Attributes(dict: dict?["attributes"] as? [String: Any])
            self.id = dict?["Id"] as? String
            self.name = dict?["Name"] as? String
        }
    }

    init(dict: [String: Any]?) {
        self.attributes = Attributes(dict: dict?["attributes"] as? [String: Any])
        self.id = dict?["Id"] as? String
        self.name = dict?["Name"] as? String
        self.piVisitPlan = dict?["PI_Visit_Plan__c"] as? String
        self.recordTypeId = dict?["RecordTypeId"] as? String
        self.gender__c = dict?["PI_Gender__c"] as? String
        self.description = dict?["Description"] as? String
        self.piSpecilization__c = dict?["PI_Specilization__c"] as? String
        self.doctorTCode__c = dict?["Doctor_T_code__c"] as? String
        self.phMobileNumber__c = dict?["PH_Mobile_Number__c"] as? String
        self.email__c = dict?["Email__c"] as? String
        self.reHQ__c = dict?["RE_HQ__c"] as? String
        self.Client_Code__c = dict?["Client_Code__c"] as? String
        self.piDivision__c = dict?["PI_Division__c"] as? String
        self.ownerId = dict?["OwnerId"] as? String
        self.type = dict?["Type"] as? String
        self.type__c = dict?["Type__c"] as? String
        self.phone = dict?["Phone"] as? String
        self.piClientCategory__c = dict?["PI_Client_Category__c"] as? String
        
        self.billingStreet = dict?["BillingStreet"] as? String
        self.billingCity = dict?["BillingCity"] as? String
        self.billingState = dict?["BillingState"] as? String
        self.billingCountry = dict?["BillingCountry"] as? String
        self.billingPostalCode = dict?["BillingPostalCode"] as? String
        
        // ✅ Updated keys to match your actual JSON
        self.latitude = dict?["GeoLocation__Latitude__s"] as? Double
        self.longitude = dict?["GeoLocation__Longitude__s"] as? Double
        
        self.owner = Owner(dict: dict?["Owner"] as? [String: Any])
    }
}

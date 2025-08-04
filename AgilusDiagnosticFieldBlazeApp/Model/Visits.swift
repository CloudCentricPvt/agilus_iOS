//
//  Visits.swift
//  FieldBlaze
//
//  Created by Sakshi on 13/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Visits {
    var id: String?
    var ownerId: String?
    var isDeleted: Bool = false
    var name: String?
    var createdDate: String?
    var createdById: String?
    var lastModifiedDate: String?
    var lastModifiedById: String?
    var systemModstamp: String?
    var lastActivityDate: String?
    var lastViewedDate: String?
    var lastReferencedDate: String?
    var dateDA: String?
    var accountRE: String?
    var checkOutTime: String?
    var zoneRE: String?
    var momTL: String?
    var checkInLatitude: Double?
    var checkInLongitude: Double?
    var checkInGeo: GeoLocation?
    var checkInTime: String?
    var checkOutLatitude: Double?
    var checkOutLongitude: Double?
    var checkOutGeo: GeoLocation?
    var visitApprovalStatus: String?
    var attribute: Attributes?
    var owner: User?
    var accountRef: Account?
    var zoneRef: Zone?
    
    struct Attributes {
        var type: String?
        var url: String?
        
        init(dict: [String: Any]) {
            self.type = dict["type"] as? String
            self.url = dict["url"] as? String
        }
    }
    
    struct GeoLocation {
        var latitude: Double?
        var longitude: Double?
        
        init(dict: [String: Any]) {
            self.latitude = dict["latitude"] as? Double
            self.longitude = dict["longitude"] as? Double
        }
    }
    
    struct User {
        var id: String?
        var name: String?
        var attributes: Attributes?
        
        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.name = dict["Name"] as? String
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attr)
            }
        }
    }
    
    struct Account {
        var name: String?
        var attributes: Attributes?
        
        init(dict: [String: Any]) {
            self.name = dict["Name"] as? String
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attr)
            }
        }
    }
    
    struct Zone {
        var name: String?
        var attributes: Attributes?
        
        init(dict: [String: Any]) {
            self.name = dict["Name"] as? String
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attr)
            }
        }
    }
    
    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String
        self.ownerId = dict["OwnerId"] as? String
        self.isDeleted = dict["IsDeleted"] as? Bool ?? false
        self.name = dict["Name"] as? String
        self.createdDate = dict["CreatedDate"] as? String
        self.createdById = dict["CreatedById"] as? String
        self.lastModifiedDate = dict["LastModifiedDate"] as? String
        self.lastModifiedById = dict["LastModifiedById"] as? String
        self.systemModstamp = dict["SystemModstamp"] as? String
        self.lastActivityDate = dict["LastActivityDate"] as? String
        self.lastViewedDate = dict["LastViewedDate"] as? String
        self.lastReferencedDate = dict["LastReferencedDate"] as? String
        self.dateDA = dict["Date_DA__c"] as? String
        self.accountRE = dict["Account_RE__c"] as? String
        self.checkOutTime = dict["Check_Out_Time_DT__c"] as? String
        self.zoneRE = dict["Zone_RE__c"] as? String
        self.momTL = dict["MOM_TL__c"] as? String
        self.checkInLatitude = dict["Check_In_Geolocation_GE__Latitude__s"] as? Double
        self.checkInLongitude = dict["Check_In_Geolocation_GE__Longitude__s"] as? Double
        if let geoDict = dict["Check_In_Geolocation_GE__c"] as? [String: Any] {
            self.checkInGeo = GeoLocation(dict: geoDict)
        }
        self.checkInTime = dict["Check_In_Time_DT__c"] as? String
        self.checkOutLatitude = dict["Check_Out_Geolocation__Latitude__s"] as? Double
        self.checkOutLongitude = dict["Check_Out_Geolocation__Longitude__s"] as? Double
        if let geoOutDict = dict["Check_Out_Geolocation__c"] as? [String: Any] {
            self.checkOutGeo = GeoLocation(dict: geoOutDict)
        }
        self.visitApprovalStatus = dict["Visit_Approval_Status__c"] as? String
        
        if let attr = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attr)
        }
        
        if let ownerDict = dict["Owner"] as? [String: Any] {
            self.owner = User(dict: ownerDict)
        }
        
        if let accountDict = dict["Account_RE__r"] as? [String: Any] {
            self.accountRef = Account(dict: accountDict)
        }
        
        if let zoneDict = dict["Zone_RE__r"] as? [String: Any] {
            self.zoneRef = Zone(dict: zoneDict)
        }
    }
}

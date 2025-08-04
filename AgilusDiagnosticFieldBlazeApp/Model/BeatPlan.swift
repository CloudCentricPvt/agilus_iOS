//
//  BeatPlan.swift
//  FieldBlaze
//
//  Created by Sakshi on 19/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct BeatPlan {
    var id: String?
    var name: String?
    var createdDate: String?
    var createdById: String?
    var ownerId: String?
    var owner: Owner?
    var assignedCustomers: [AssignedCustomer] = []
    var attribute: Attributes?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? ""
            self.url = dict["url"] as? String ?? ""
        }
    }

    struct Owner {
        var id: String?
        var name: String?
        var attribute: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String ?? ""
            self.name = dict["Name"] as? String ?? ""
            if let attr = dict["attributes"] as? [String: Any] {
                self.attribute = Attributes(dict: attr)
            }
        }
    }

    struct AssignedCustomer {
        var id: String?
        var isActive: Bool = false
        var account: AccountRE?
        var attribute: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.isActive = dict["CB_Is_Active__c"] as? Bool ?? false
            if let accountDict = dict["Account_RE__r"] as? [String: Any] {
                self.account = AccountRE(dict: accountDict)
            }
            if let attr = dict["attributes"] as? [String: Any] {
                self.attribute = Attributes(dict: attr)
            }
        }
    }

    struct AccountRE {
        var id: String?
        var name: String?
        var type: String?
        var attribute: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String ?? ""
            self.name = dict["Name"] as? String ?? ""
            self.type = dict["Type__c"] as? String ?? ""
            if let attr = dict["attributes"] as? [String: Any] {
                self.attribute = Attributes(dict: attr)
            }
        }
    }


    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? ""
        self.name = dict["Name"] as? String ?? ""
        self.createdDate = dict["CreatedDate"] as? String ?? ""
        self.createdById = dict["CreatedById"] as? String ?? ""
        self.ownerId = dict["OwnerId"] as? String ?? ""

        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attrDict)
        }

        if let ownerDict = dict["Owner"] as? [String: Any] {
            self.owner = Owner(dict: ownerDict)
        }

        if let assignedContainer = dict["Assigned_Customer__r"] as? [String: Any],
           let assignedRecords = assignedContainer["records"] as? [[String: Any]] {
            self.assignedCustomers = assignedRecords.map { AssignedCustomer(dict: $0) }
        }
    }
}

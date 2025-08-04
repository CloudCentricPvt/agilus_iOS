//
//  Expense.swift
//  FieldBlaze
//
//  Created by Sakshi on 29/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Expense {
    var id: String?
    var name: String?
    var approvalStatus: String?
    var startDate: String?
    var endDate: String?
    var owner: Owner?
    var attributes: Attributes?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? EMPTY
            self.url = dict["url"] as? String ?? EMPTY
        }
    }

    struct Owner {
        var id: String?
        var name: String?
        var attributes: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String ?? EMPTY
            self.name = dict["Name"] as? String ?? EMPTY
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attr)
            }
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? EMPTY
        self.name = dict["Name"] as? String ?? EMPTY
        self.approvalStatus = dict["Approval_Status__c"] as? String ?? EMPTY
        self.endDate = dict["End_Date__c"] as? String ?? EMPTY
        self.startDate = dict["Start_Date__c"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attr)
        }

        if let ownerDict = dict["Owner"] as? [String: Any] {
            self.owner = Owner(dict: ownerDict)
        }
    }
}

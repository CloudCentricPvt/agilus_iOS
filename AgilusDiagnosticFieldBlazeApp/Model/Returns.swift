//
//  Returns.swift
//  FieldBlaze
//
//  Created by Sakshi on 16/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Returns {
    var id: String?
    var date: String?
    var name: String?
    var createdDate: String?
    var account: Account?
    var attribute: Attributes?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? EMPTY
            self.url = dict["url"] as? String ?? EMPTY
        }
    }

    struct Account {
        var id: String?
        var name: String?
        var attribute: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String ?? EMPTY
            self.name = dict["Name"] as? String ?? EMPTY

            if let attr = dict["attributes"] as? [String: Any] {
                self.attribute = Attributes(dict: attr)
            }
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? EMPTY
        self.date = dict["Date__c"] as? String ?? EMPTY
        self.name = dict["Name"] as? String ?? EMPTY
        self.createdDate = dict["CreatedDate"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attr)
        }

        if let accDict = dict["Account__r"] as? [String: Any] {
            self.account = Account(dict: accDict)
        }
    }
}

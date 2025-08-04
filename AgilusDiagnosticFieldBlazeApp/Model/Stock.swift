//
//  Stock.swift
//  FieldBlaze
//
//  Created by Sakshi on 16/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Stock {
    var id: String?
    var name: String?
    var date: String?
    var ownerId: String?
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
            
            if let attrDict = dict["attributes"] as? [String: Any] {
                self.attribute = Attributes(dict: attrDict)
            }
        }
    }

    init() {}

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? EMPTY
        self.name = dict["Name"] as? String ?? EMPTY
        self.date = dict["Date__c"] as? String ?? EMPTY
        self.ownerId = dict["OwnerId"] as? String ?? EMPTY

        if let accDict = dict["Account__r"] as? [String: Any] {
            self.account = Account(dict: accDict)
        }

        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attrDict)
        }
    }
}

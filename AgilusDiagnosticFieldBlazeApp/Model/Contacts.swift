//
//  Contacts.swift
//  FieldBlaze
//
//  Created by Sakshi on 13/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Contacts {
    var id: String?
    var email: String?
    var name: String?
    var lastName: String?
    var description: String?
    var department: String?
    var phone: String?
    var firstName: String?
    var accountId: String?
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
        self.email = dict["Email"] as? String
        self.name = dict["Name"] as? String
        self.lastName = dict["LastName"] as? String
        self.description = dict["Description"] as? String
        self.department = dict["Department"] as? String
        self.phone = dict["Phone"] as? String
        self.firstName = dict["FirstName"] as? String
        self.accountId = dict["AccountId"] as? String

        if let attributesDict = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attributesDict)
        }
    }
}

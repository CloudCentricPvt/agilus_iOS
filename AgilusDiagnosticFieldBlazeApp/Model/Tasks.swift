//
//  Tasks.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Tasks {
    var id: String?
    var status: String?
    var priority: String?
    var description: String?
    var subject: String?
    var createdDate: String?
    var activityDate: String?
    var ownerId: String?
    var attributes: Attributes?
    var owner: Owner?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? EMPTY
            self.url = dict["url"] as? String ?? EMPTY
        }
    }

    struct Owner {
        var name: String?
        var id: String?
        var attributes: Attributes?

        init(dict: [String: Any]) {
            self.name = dict["Name"] as? String ?? EMPTY
            self.id = dict["Id"] as? String ?? EMPTY
            if let attr = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attr)
            }
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? EMPTY
        self.status = dict["Status"] as? String ?? EMPTY
        self.priority = dict["Priority"] as? String ?? EMPTY
        self.description = dict["Description"] as? String ?? EMPTY
        self.subject = dict["Subject"] as? String ?? EMPTY
        self.createdDate = dict["CreatedDate"] as? String ?? EMPTY
        self.activityDate = dict["ActivityDate"] as? String ?? EMPTY
        self.ownerId = dict["OwnerId"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attr)
        }
        if let ownerDict = dict["Owner"] as? [String: Any] {
            self.owner = Owner(dict: ownerDict)
        }
    }
}

//
//  ParentAccount.swift
//  FieldBlaze
//
//  Created by Sakshi on 07/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct ParentAccount {
    var id: String
    var name: String
    var attribute: Attribute?

    struct Attribute {
        var type: String
        var url: String
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? ""
        self.name = dict["Name"] as? String ?? ""
        
        if let attributesDict = dict["attributes"] as? [String: Any] {
            let type = attributesDict["type"] as? String ?? ""
            let url = attributesDict["url"] as? String ?? ""
            self.attribute = Attribute(type: type, url: url)
        }
    }
}

//
//  HeadQuarters.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 30/06/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct HeadQuarters {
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

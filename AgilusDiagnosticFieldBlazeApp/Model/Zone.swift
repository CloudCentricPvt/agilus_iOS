//
//  Zone.swift
//  FieldBlaze
//
//  Created by Sakshi on 07/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Zone {
    var id: String?
    var name: String?
    var attribute: Attributes?
    
    struct Attributes {
        var type: String?
        var url: String?
    }
    
    init() {}
    
    init(dict: [String: Any]?) {
        self.id = dict?["Id"] as? String ?? EMPTY
        self.name = dict?["Name"] as? String ?? EMPTY
        
        if let attributesDict = dict?["attributes"] as? [String: Any] {
            self.attribute = Attributes(
                type: attributesDict["type"] as? String ?? EMPTY,
                url: attributesDict["url"] as? String ?? EMPTY
            )
        }

    }
}

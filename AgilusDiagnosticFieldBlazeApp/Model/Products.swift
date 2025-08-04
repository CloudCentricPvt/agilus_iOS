//
//  Products.swift
//  FieldBlaze
//
//  Created by Sakshi on 04/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Products {
    var id: String?
    var name: String?
    var attributes: Attributes?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? EMPTY
            self.url = dict["url"] as? String ?? EMPTY
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? EMPTY
        self.name = dict["Name"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attr)
        }
    }
}

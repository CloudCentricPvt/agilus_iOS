//
//  Passbook.swift
//  FieldBlaze
//
//  Created by Sakshi on 01/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Passbook {
    var id: String?
    var name: String?
    var attributes: Attributes?

    struct Attributes {
        var type: String?
        var url: String?
    }

    init() {}

    init(dict: [String: Any]?) {
        print(dict ?? [:])
        self.id = dict?["Id"] as? String ?? EMPTY
        self.name = dict?["Name"] as? String ?? EMPTY

        if let attributesDict = dict?["attributes"] as? [String: Any] {
            self.attributes = Attributes(
                type: attributesDict["type"] as? String ?? EMPTY,
                url: attributesDict["url"] as? String ?? EMPTY
            )
        }
    }
}

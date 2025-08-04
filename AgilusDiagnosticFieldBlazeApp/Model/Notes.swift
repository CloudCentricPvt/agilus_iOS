//
//  Notes.swift
//  FieldBlaze
//
//  Created by Sakshi on 02/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Notes {
    var id: String?
    var title: String?
    var contentUrl: String?
    var textPreview: String?
    var createdDate: String?
    var ownerId: String?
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
        self.title = dict["Title"] as? String ?? EMPTY
        self.contentUrl = dict["Content"] as? String ?? EMPTY
        self.textPreview = dict["TextPreview"] as? String ?? EMPTY
        self.createdDate = dict["CreatedDate"] as? String ?? EMPTY
        self.ownerId = dict["OwnerId"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attr)
        }
    }
}

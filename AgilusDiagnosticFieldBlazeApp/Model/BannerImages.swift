//
//  BannerImages.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 02/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct BannerImage {
    var id: String
    var name: String
    var announcementImage: String
    var attribute: Attribute?

    struct Attribute {
        var type: String
        var url: String

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? ""
            self.url = dict["url"] as? String ?? ""
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? ""
        self.name = dict["Name"] as? String ?? ""
        self.announcementImage = dict["Announcement_Image__c"] as? String ?? ""

        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attribute = Attribute(dict: attrDict)
        }
    }
}

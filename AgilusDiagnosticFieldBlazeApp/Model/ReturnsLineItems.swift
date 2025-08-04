//
//  ReturnsLineItems.swift
//  FieldBlaze
//
//  Created by Sakshi on 19/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct ReturnsLineItems {
    var id: String
    var name: String
    var quantity: Double
    var productId: String
    var returnType: String?
    var returnId: String
    var attributes: Attributes

    struct Attributes {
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
        self.quantity = dict["Quantity__c"] as? Double ?? 0.0
        self.productId = dict["Product__c"] as? String ?? ""
        self.returnType = dict["Return_Type__c"] as? String
        self.returnId = dict["Return__c"] as? String ?? ""
        self.attributes = Attributes(dict: dict["attributes"] as? [String: Any] ?? [:])
    }
}

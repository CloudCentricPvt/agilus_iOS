//
//  StockLineItems.swift
//  FieldBlaze
//
//  Created by Sakshi on 19/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct StockLineItems {
    var id: String
    var name: String
    var quantity: Double
    var product: Product?
    var attributes: Attributes

    struct Attributes {
        var type: String
        var url: String

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? ""
            self.url = dict["url"] as? String ?? ""
        }
    }

    struct Product {
        var id: String
        var name: String
        var attributes: Attributes

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String ?? ""
            self.name = dict["Name"] as? String ?? ""
            self.attributes = Attributes(dict: dict["attributes"] as? [String: Any] ?? [:])
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String ?? ""
        self.name = dict["Name"] as? String ?? ""
        self.quantity = dict["Quantity__c"] as? Double ?? 0.0
        self.attributes = Attributes(dict: dict["attributes"] as? [String: Any] ?? [:])

        if let productDict = dict["Product__r"] as? [String: Any] {
            self.product = Product(dict: productDict)
        }
    }
}

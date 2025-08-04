//
//  Scheme.swift
//  FieldBlaze
//
//  Created by Sakshi on 21/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Scheme {
    var id: String?
    var schemeId: String?
    var productId: String?
    var name: String?
    var description: String?
    var minimumOrderValue: Double?
    var discountValue: Double?
    var discountType: String?
    var minimumQuantity: Double?
    var type: String?
    var schemeCode: String?
    var startDate: String?
    var endDate: String?
    var attribute: Attributes?
    var schemeAttributes: Attributes?
    var productAttributes: Attributes?
    var productName: String?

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
        self.schemeId = dict["Scheme__c"] as? String ?? EMPTY
        self.productId = dict["Product__c"] as? String ?? EMPTY

        if let attr = dict["attributes"] as? [String: Any] {
            self.attribute = Attributes(dict: attr)
        }

        if dict["Scheme__r"] == nil {
            self.name = dict["Name"] as? String ?? EMPTY
            self.description = dict["Description__c"] as? String ?? EMPTY
            self.minimumOrderValue = dict["Minimum_Order_Value__c"] as? Double ?? 0.0
            self.discountValue = dict["Discount_Value__c"] as? Double ?? 0.0
            self.discountType = dict["Discount_Type__c"] as? String ?? EMPTY
            self.minimumQuantity = dict["Minimum_Quantity__c"] as? Double ?? 0.0
            self.type = dict["Type__c"] as? String ?? EMPTY
            self.schemeCode = dict["Scheme_Code__c"] as? String ?? EMPTY
            self.startDate =  dict["Start_Date__c"] as? String ?? EMPTY
            self.endDate = dict["End_Date__c"] as? String ?? EMPTY
        }

        if let schemeData = dict["Scheme__r"] as? [String: Any] {
            self.schemeAttributes = Attributes(dict: schemeData["attributes"] as? [String: Any] ?? [:])
            self.name = schemeData["Name"] as? String ?? EMPTY
            self.description = schemeData["Description__c"] as? String ?? EMPTY
            self.minimumOrderValue = schemeData["Minimum_Order_Value__c"] as? Double ?? 0.0
            self.discountValue = schemeData["Discount_Value__c"] as? Double ?? 0.0
            self.discountType = schemeData["Discount_Type__c"] as? String ?? EMPTY
            self.minimumQuantity = schemeData["Minimum_Quantity__c"] as? Double ?? 0.0
            self.type = schemeData["Type__c"] as? String ?? EMPTY
            self.schemeCode = schemeData["Scheme_Code__c"] as? String ?? EMPTY
        }

        if let productData = dict["Product__r"] as? [String: Any] {
            self.productAttributes = Attributes(dict: productData["attributes"] as? [String: Any] ?? [:])
            self.productName = productData["Name"] as? String ?? EMPTY
        }
    }
}

//
//  Order.swift
//  FieldBlaze
//
//  Created by Sakshi on 16/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Order {
    var id: String?
    var name: String?
    var daOrderDate: String?
    var daOrderDeliveryDate: String?
    var totalAmount: Double?
    var totalAmountAfterDiscount: Double?
    var totalAmountWithGST: Double?
    var rePriceBookId: String?
    var rePriceBookName: String?
    var schemeCode: String?
    var salesPerson: SalesPersonReference?
    var reAccount: AccountReference?
    var attributes: Attributes?
    var lineItems: [LineItem] = []

    var billingCountry: String?
    var billingState: String?
    var billingCity: String?
    var billingStreet: String?
    var billingPostalCode: String?

    var shippingCountry: String?
    var shippingState: String?
    var shippingCity: String?
    var shippingStreet: String?
    var shippingPostalCode: String?

    struct Attributes {
        var type: String?
        var url: String?

        init(dict: [String: Any]) {
            self.type = dict["type"] as? String
            self.url = dict["url"] as? String
        }
    }

    struct AccountReference {
        var id: String?
        var name: String?
        var attributes: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.name = dict["Name"] as? String
            if let attributesDict = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attributesDict)
            }
        }
    }

    struct SalesPersonReference {
        var name: String?
        var attributes: Attributes?

        init(dict: [String: Any]) {
            self.name = dict["Name"] as? String
            if let attributesDict = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attributesDict)
            }
        }
    }

    struct LineItem {
        var id: String?
        var reProductId: String?
        var nuQuantity: Double?
        var cuTotalPrice: Double?
        var piDiscount: String?
        var cuDiscountAmount: Double?
        var cuListPrice: Double?
        var cuSalesPrice: Double?
        var cuAmount: Double?
        var cuAmountAfterDiscount: Double?
        var cuAmountWithGST: Double?
        var schemeCode: String?
        var attributes: Attributes?

        init(dict: [String: Any]) {
            self.id = dict["Id"] as? String
            self.reProductId = dict["RE_Product__c"] as? String
            self.nuQuantity = dict["NU_Quantity__c"] as? Double
            self.cuTotalPrice = dict["CU_Total_Price__c"] as? Double
            self.piDiscount = dict["PI_Discount__c"] as? String
            self.cuDiscountAmount = dict["CU_Discount_Amount__c"] as? Double
            self.cuListPrice = dict["CU_List_Price__c"] as? Double
            self.cuSalesPrice = dict["CU_Sales_Price__c"] as? Double
            self.cuAmount = dict["CU_Amount__c"] as? Double
            self.cuAmountAfterDiscount = dict["CU_Amount_After_Discount__c"] as? Double
            self.cuAmountWithGST = dict["CU_Amount_with_GST__c"] as? Double
            self.schemeCode = dict["Scheme_Code__c"] as? String
            if let attributesDict = dict["attributes"] as? [String: Any] {
                self.attributes = Attributes(dict: attributesDict)
            }
        }
    }

    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String
        self.name = dict["Name"] as? String
        self.daOrderDate = dict["DA_Order_Date__c"] as? String
        self.daOrderDeliveryDate = dict["DA_Order_Delivery_Date__c"] as? String

        self.totalAmount = dict["Total_Amount__c"] as? Double
        self.totalAmountAfterDiscount = dict["Total_amount_After_Discount__c"] as? Double
        self.totalAmountWithGST = dict["Total_Amount_with_GST__c"] as? Double

        self.rePriceBookId = dict["RE_Price_Book__c"] as? String
        self.schemeCode = dict["Scheme_Code__c"] as? String

        self.billingCountry = dict["Billing_Address_Country__c"] as? String
        self.billingState = dict["Billing_Address_State__c"] as? String
        self.billingCity = dict["Billing_Address__c"] as? String
        self.billingStreet = dict["Billing_Address_Street__c"] as? String
        self.billingPostalCode = "\(dict["Billing_Address_Postal_Code__c"] as? Int ?? 0)"

        self.shippingCountry = dict["Shipping_Address_Country__c"] as? String
        self.shippingState = dict["Shipping_Address_State__c"] as? String
        self.shippingCity = dict["Shipping_Address_City__c"] as? String
        self.shippingStreet = dict["Shipping_Address_Street__c"] as? String
        self.shippingPostalCode = "\(dict["Shipping_Address_Postal_Code__c"] as? Int ?? 0)"

        if let accountDict = dict["RE_Account__r"] as? [String: Any] {
            self.reAccount = AccountReference(dict: accountDict)
        }

        if let salesPersonDict = dict["Sales_Person__r"] as? [String: Any] {
            self.salesPerson = SalesPersonReference(dict: salesPersonDict)
        }

        if let priceBookDict = dict["RE_Price_Book__r"] as? [String: Any] {
            self.rePriceBookName = priceBookDict["Name"] as? String
        }

        if let attributesDict = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attributesDict)
        }

        if let lineItemWrapper = dict["Sales_Order_Line_Items__r"] as? [String: Any],
           let records = lineItemWrapper["records"] as? [[String: Any]] {
            self.lineItems = records.map { LineItem(dict: $0) }
        }
    }
}

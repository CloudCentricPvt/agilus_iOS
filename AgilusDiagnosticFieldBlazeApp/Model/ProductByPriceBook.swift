//
//  ProductByPriceBook.swift
//  FieldBlaze
//
//  Created by Sakshi on 01/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct ProductByPriceBook {
    var id: String?
    var name: String?
    var productCode: String?
    var cuListPrice: String?
    var attributes: Attributes?
    var product: Product?
    var priceBook: PriceBook?

    struct Attributes {
        var type: String?
        var url: String?
    }

    struct Product {
        var id: String?
        var name: String?
        var productSKU: String?
        var displayURL: String?
        var attributes: Attributes?

        init(dict: [String: Any]?) {
            self.id = dict?["Id"] as? String ?? EMPTY
            self.name = dict?["Name"] as? String ?? EMPTY
            self.productSKU = dict?["Product_SKU__c"] as? String ?? EMPTY
            self.displayURL = dict?["Display_URL__c"] as? String ?? EMPTY

            if let attributesDict = dict?["attributes"] as? [String: Any] {
                self.attributes = Attributes(
                    type: attributesDict["type"] as? String ?? EMPTY,
                    url: attributesDict["url"] as? String ?? EMPTY
                )
            }
        }
    }

    struct PriceBook {
        var id: String?
        var name: String?
        var attributes: Attributes?

        init(dict: [String: Any]?) {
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

    init() {}

    init(dict: [String: Any]?) {
        print(dict ?? [:])

        self.id = dict?["Id"] as? String ?? EMPTY
        self.name = dict?["Name"] as? String ?? EMPTY
        self.productCode = dict?["Product_Code__c"] as? String ?? EMPTY
        self.cuListPrice = "\(dict?["CU_List_Price__c"] ?? EMPTY)"

        if let attributesDict = dict?["attributes"] as? [String: Any] {
            self.attributes = Attributes(
                type: attributesDict["type"] as? String ?? EMPTY,
                url: attributesDict["url"] as? String ?? EMPTY
            )
        }

        if let productDict = dict?["Product__r"] as? [String: Any] {
            self.product = Product(dict: productDict)
        }

        if let priceBookDict = dict?["Price_Book__r"] as? [String: Any] {
            self.priceBook = PriceBook(dict: priceBookDict)
        }
    }
}

//
//  Holidays.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 28/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct Holiday {
    var name: String
    var date: String
    var attributes: Attributes?
    
    struct Attributes {
        var type: String
        var url: String
        
        init(dict: [String: Any]) {
            self.type = dict["type"] as? String ?? ""
            self.url = dict["url"] as? String ?? ""
        }
    }
    
    init(dict: [String: Any]) {
        self.name = dict["Name"] as? String ?? ""
        self.date = dict["Date__c"] as? String ?? ""
        
        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attrDict)
        }
    }
}

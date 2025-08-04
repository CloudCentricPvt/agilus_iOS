//
//  UserModel.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 07/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation

struct UserModel {
    var id: String?
    var name: String?
    var attributes: Attributes?
    
    struct Attributes {
        var type: String?
        var url: String?
        
        init(dict: [String: Any]) {
            self.type = dict["type"] as? String
            self.url = dict["url"] as? String
        }
    }
    
    init(dict: [String: Any]) {
        self.id = dict["Id"] as? String
        self.name = dict["Name"] as? String
        
        if let attrDict = dict["attributes"] as? [String: Any] {
            self.attributes = Attributes(dict: attrDict)
        }
    }
}

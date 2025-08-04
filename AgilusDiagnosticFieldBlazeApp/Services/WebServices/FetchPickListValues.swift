//
//  FetchPickListValues.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 24/06/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class FetchPickListValues {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    var picklistOptionsDict: [String: [(label: String, value: String)]] = [:]
    
    func fetchPicklistValues(objectName: String, fieldNames: [String]) async {
        let request = RestClient.shared.requestForDescribe(withObjectType: objectName, apiVersion: nil)
        do {
            let response = try await RestClient.shared.send(request: request)
            if let resultDict = try response.asJson() as? [String: Any],
               let fields = resultDict["fields"] as? [[String: Any]] {
                
                for fieldName in fieldNames {
                    if let targetField = fields.first(where: { ($0["name"] as? String) == fieldName }),
                       let picklistValues = targetField["picklistValues"] as? [[String: Any]] {
                        
                        let values = picklistValues.compactMap { item -> (label: String, value: String)? in
                            if let label = item["label"] as? String,
                               let value = item["value"] as? String {
                                return (label, value)
                            }
                            return nil
                        }
                        self.picklistOptionsDict[fieldName] = values
                        
                        print("Picklist values for \(fieldName):")
                        for (label, value) in values {
                            print("Field: \(fieldName) | Label: \(label), Value: \(value)")
                        }
                        
                    } else {
                        print("Field \(fieldName) not found or has no picklist values.")
                    }
                }
            } else {
                print("Unable to parse describe result.")
            }
        } catch {
            print("Error fetching describe metadata: \(error)")
        }
    }
    
    
//    func attendancePickList(objectName: String, fieldName: String) async {
//        let endpoint = "/services/data/v59.0/ui-api/object-info/\(objectName)/picklist-values/\(recordTypeId)/\(fieldName)"
//        
//        let request = RestRequest(method: .GET, path: Defaults.instanceUrl ?? EMPTY, queryParams: nil)
//        
//        do {
//            let response = try await RestClient.shared.send(request: request)
//            
//            if let resultDict = try response.asJson() as? [String: Any],
//               let valuesArray = resultDict["values"] as? [[String: Any]] {
//                
//                let values = valuesArray.compactMap { item -> (label: String, value: String)? in
//                    if let label = item["label"] as? String,
//                       let value = item["value"] as? String {
//                        return (label, value)
//                    }
//                    return nil
//                }
//                
//                picklistOptionsDict[fieldName] = values
//                
//                print("Fetched picklist for \(fieldName):")
//                for (label, value) in values {
//                    print("Label: \(label), Value: \(value)")
//                }
//                
//            } else {
//                print("Invalid picklist response format")
//            }
//        } catch {
//            print("Error fetching picklist: \(error)")
//        }
//    }
}
    

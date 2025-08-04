//
//  SchemeWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 21/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class SchemeWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getSchemes(isFromHome: Bool, productId: String, type: String,  outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            var soqlQuery: String = ""
            if isFromHome {
                soqlQuery = """
                                    SELECT Id, OwnerId, IsDeleted, Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, \
                                    SystemModstamp, LastViewedDate, LastReferencedDate, Start_Date__c, End_Date__c, Description__c, \
                                    Minimum_Order_Value__c, Discount_Value__c, Type__c, Scheme_Code__c, Discount_Type__c, \
                                    Minimum_Quantity__c, Status__c FROM Schemes__c WHERE Status__c = true
                                    """
            } else {
                soqlQuery = """
                           SELECT Id,Scheme__c,Scheme__r.Scheme_Code__c,Scheme__r.Type__c,Scheme__r.Name, Scheme__r.Minimum_Order_Value__c,Scheme__r.Description__c,Scheme__r.Discount_Value__c,Scheme__r.Discount_Type__c,Scheme__r.Minimum_Quantity__c,Product__c,Product__r.Name FROM Product_Scheme__c WHERE Product__c = '\(productId)' And Status__c = true
                           """
            }
            print("SOQL Query Schemes__c: \(soqlQuery)")
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v59.0")
            
            do {
                let response: RestResponse = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse {
                    let statusCode = urlResponse.statusCode
                    print("HTTP Status Code: \(statusCode)")
                    
                    if statusCode == 401 {
                        DispatchQueue.main.async {
                            Utility.logoutAction()
                        }
                        outerClosure("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                        return
                    }
                }
                
                if let jsonObject = try response.asJson() as? [String: Any] {
                    outerClosure(nil, jsonObject, .success)
                } else {
                    outerClosure("Invalid JSON format", nil, .error)
                }
            } catch {
                print("Error fetching contacts: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}







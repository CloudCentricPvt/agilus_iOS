//
//  ReturnsWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 16/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class ReturnsWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getAllreturns(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Account__r.Name,Account__r.Id, Date__c, Name, OwnerId  FROM Return__c WHERE OwnerId = '\(Defaults.userId ?? EMPTY)' ORDER BY CreatedDate DESC NULLS LAST"
            print("SOQL Query Return__c: \(soqlQuery)")
            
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
    
    func getAllreturnsLineItmes(id: String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name, Quantity__c, Product__c,Return_Type__c,Return__c FROM Return_Item__c WHERE Return__c = '\(id)'"
            print("SOQL Query Return__c: \(soqlQuery)")
            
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





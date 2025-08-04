//
//  BeatPlanWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 19/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class BeatPlanWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getBeatPlans(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name, CreatedDate,(SELECT Id, Account_RE__r.Id,CB_Is_Active__c ,Account_RE__r.Name,Account_RE__r.Type__c FROM Assigned_Customer__r), Owner.Id, Owner.Name FROM Beat_Plan__c WHERE OwnerId = '\(Defaults.userId ?? EMPTY)'"
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v52.0")
            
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
                print("Error fetching beat plans: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
    
    func getBeatPlansByBeatId(beatId: String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name,(SELECT Id, Account_RE__r.Id,CB_Is_Active__c ,Account_RE__r.Name,Account_RE__r.Type__c FROM Assigned_Customer__r), Owner.Id, Owner.Name FROM Beat_Plan__c WHERE Id = \(beatId) AND OwnerId = \(Defaults.userId ?? EMPTY)"
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v52.0")
            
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
                print("Error fetching beat plans: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}






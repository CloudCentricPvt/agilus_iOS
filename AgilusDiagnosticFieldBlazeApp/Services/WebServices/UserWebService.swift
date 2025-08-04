//
//  UserWebService.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 07/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class UserWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getUsers(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name FROM User"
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
                print("Error fetching customers: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
    
    func fetchCurrentSalesforceUserDetails(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            guard let userAccount = UserAccountManager.shared.currentUserAccount,
                  let userId = userAccount.credentials.userId else {
                outerClosure("⚠️ No logged-in Salesforce user", nil, .error)
                return
            }
            
            let soqlQuery = "SELECT Id, Name, Username, Email FROM User WHERE Id = '\(userId)'"
            print("SOQL Query: \(soqlQuery)")
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v59.0")
            
            do {
                // ✅ Use async/await version of send
                let response: RestResponse = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse,
                   urlResponse.statusCode == 401 {
                    DispatchQueue.main.async {
                        Utility.logoutAction()
                    }
                    outerClosure("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                    return
                }
                
                if let jsonObject = try response.asJson() as? [String: Any],
                   let records = jsonObject["records"] as? [[String: Any]],
                   let userDict = records.first {
                    
                    // ✅ Parse User Info
                    let name = userDict["Name"] as? String ?? "Unknown"
                    let username = userDict["Username"] as? String ?? "N/A"
                    let email = userDict["Email"] as? String ?? "N/A"
                    
                    print("✅ User Name: \(name)")
                    print("✅ Username: \(username)")
                    print("✅ Email: \(email)")
                    
                    // ✅ Save to global
                    GlobalData.user = User(dict: userDict)
                    
                    outerClosure(nil, userDict, .success)
                } else {
                    outerClosure("Invalid JSON format", nil, .error)
                }
            } catch {
                print("❌ Error fetching user details: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
    
    
}

//
//  TasksWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class TasksWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getTasks(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id, Status, Priority, Description, Subject, CreatedDate \
            FROM Task \
            WHERE OwnerId = '\(Defaults.userId ?? EMPTY)' \
            ORDER BY CreatedDate DESC
            """
            print("SOQL Query Task: \(soqlQuery)")
            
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
                print("Error fetching tasks: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}

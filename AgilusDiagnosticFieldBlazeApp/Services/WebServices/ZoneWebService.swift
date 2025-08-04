//
//  ZoneWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 07/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class ZoneWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getAllZone(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name FROM Zone__c ORDER BY Name ASC NULLS LAST"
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
                print("Error fetching zones: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}

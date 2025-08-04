//
//  ApprovalWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 27/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class ApprovalWebService {
    func getApprovals(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
                            SELECT 
                                ActorId, 
                                CreatedById, 
                                CreatedBy.Name, 
                                CreatedDate, 
                                Id, 
                                OriginalActorId, 
                                ProcessInstanceId, 
                                ProcessInstance.Status, 
                                ProcessInstance.ProcessDefinition.Name, 
                                ProcessInstance.SubmittedById, 
                                ProcessInstance.TargetObjectId, 
                                ProcessInstance.TargetObject.Type, 
                                ProcessInstance.TargetObject.Name 
                            FROM 
                                ProcessInstanceWorkitem 
                            WHERE 
                                ProcessInstance.SubmittedById = '\(Defaults.userId ?? EMPTY)' 
                            ORDER BY 
                                CreatedDate DESC NULLS LAST
                            """
            print("SOQL Query Approvals: \(soqlQuery)")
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
                print("Error fetching accounts: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}


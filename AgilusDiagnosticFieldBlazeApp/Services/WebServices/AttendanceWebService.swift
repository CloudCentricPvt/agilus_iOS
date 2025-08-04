//
//  AttendanceWebService.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 23/06/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class AttendanceWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func sendAttendance(param: [String: Any], outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        guard let instanceUrl = Defaults.instanceUrl else {
            outerClosure("Invalid instance URL", nil, .error)
            return
        }
        let path = endPoint.SEND_ATTENDANCE
        let request = RestRequest(method: .POST, path: path, queryParams: nil)
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: param, options: [])
            request.setCustomRequestBodyData(bodyData, contentType: "application/json")
        } catch {
            outerClosure("Invalid parameters", nil, .error)
            return
        }
        Task {
            do {
                let response = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse {
                    let statusCode = urlResponse.statusCode
                    print("HTTP Status Code: \(statusCode)")
                    
                    if statusCode == 401 {
                        DispatchQueue.main.async {
                            Utility.logoutAction()
                            outerClosure("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                        }
                        return
                    }
                }
                
                let data = response.asData()
                if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    DispatchQueue.main.async {
                        outerClosure(nil, jsonObject, .success)
                    }
                } else {
                    DispatchQueue.main.async {
                        outerClosure("Invalid response data", nil, .error)
                    }
                }
                
            } catch {
                print("Error sending sales order: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    outerClosure(error.localizedDescription, nil, .error)
                }
            }
        }
    }
    
    func getAllAttendance(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Name, PunchInTime__c, Date__c, PunchOutTime__c, TotalHours__c,Travel__c,Plan_Visit__c,Actual_Visits__c FROM Attendance__c where OwnerId='\(Defaults.userId ?? EMPTY)'"
            print("SOQL Query Attendance__c: \(soqlQuery)")
            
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
    



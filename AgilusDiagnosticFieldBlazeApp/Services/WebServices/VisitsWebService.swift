//
//  VisitsWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 13/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class VisitsWebService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getAllVisits(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id, Owner.Id, Owner.Name, OwnerId, IsDeleted, Name, Account_RE__r.Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, LastActivityDate, LastViewedDate, LastReferencedDate, Date_DA__c, Account_RE__c,  Check_Out_Time_DT__c, Zone_RE__c, Zone_RE__r.Name, MOM_TL__c, Check_In_Geolocation_GE__Latitude__s, Check_In_Geolocation_GE__Longitude__s, Check_In_Geolocation_GE__c, Check_In_Time_DT__c, Check_Out_Geolocation__Latitude__s, Check_Out_Geolocation__Longitude__s, Check_Out_Geolocation__c, Visit_Approval_Status__c FROM Visit__c WHERE OwnerId = '\(Defaults.userId ?? EMPTY)'
            """
            print("SOQL Query Visit__c: \(soqlQuery)")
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
    
    func getTodaysVisits(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id, AccountName__c, Account1__r.Id, Planned_start_Date__c, Actual_Start_Time__c,
            Planned_Start_Time__c, Planned_End_Time__c, Status__c, CheckedInLatitude__c,
            Comments__c, CheckedInLongitude__c, Date__c, CheckedOutLatitude__c,
            CheckedOutLongitude__c, Approval_StatusFor__c, Account1__r.Name,
             Account1__r.Type__c, Account1__r.Email__c, Account1__r.PH_Mobile_Number__c,
             Account1__r.Doctor_T_code__c, Name, Account1__r.BillingStreet,
                  Account1__r.BillingCity, Account1__r.BillingState, Account1__r.BillingCountry,
                   Location__c, Account1__r.BillingPostalCode, Working_With_1_Name__c, OwnerId FROM Visit__c
            """
            print("SOQL Query Visit__c: \(soqlQuery)")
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
    
    func getVisitDataById(visitPlanId: String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id, Name, Status__c, Visit_Plans__r.Id, Visit_Plans__r.Name, Account1__r.Id, Account1__r.Name, Account1__r.Type__c, Account1__r.PI_Specilization__c, Visit_Participant_1__r.Id, Visit_Participant_1__r.Name, Beat_Plan__r.Name, Date__c, CreatedDate, OwnerId FROM Visit__c WHERE Visit_Plans__c = '\(visitPlanId)' AND OwnerId = '\(Defaults.userId ?? EMPTY)' ORDER BY CreatedDate DESC
            """
            print("SOQL Query Visit__c: \(soqlQuery)")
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
    
    func getAllTourPlans(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id,Name,Visit_Plan_End_Date__c,Visit_Plan_Start_Date__c,Approval_Status__c, CreatedDate FROM Visit_Plan__c ORDER BY CreatedDate DESC
            """
            print("SOQL Query Visit_Plan__c: \(soqlQuery)")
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
                print("Error fetching Visit_Plan__c: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}


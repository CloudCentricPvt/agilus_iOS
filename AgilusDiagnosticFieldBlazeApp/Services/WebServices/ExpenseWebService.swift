//
//  ExpenseWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 29/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class ExpenseWebService {
    func getExpenses(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
                            SELECT Id, Name, Approval_Status__c,End_Date__c, Start_Date__c,  Owner.Id, Owner.Name FROM Expenses__c where OwnerId =  '\(Defaults.userId ?? EMPTY)'
                            """
            print("SOQL Query expense: \(soqlQuery)")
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
    
    func getExpensesLineItem(expenseId: String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
                            SELECT Id, Name,  Expenses__c, Vehicle_Type__c, Other_Expense__c, Expense_Type__c,   Expense_Date__c, Owner.Id, Owner.Name FROM Expense_Type__c Where Expenses__c =   '\(expenseId)'
                            """
            print("SOQL Query expense Line Item: \(soqlQuery)")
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



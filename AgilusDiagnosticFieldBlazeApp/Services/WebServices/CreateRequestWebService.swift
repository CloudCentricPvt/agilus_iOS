//
//  CreateRequestWebService.swift
//  FieldBlaze
//
//  Created by Sakshi on 29/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class CreateRequestWebService {
    static let shared = CreateRequestWebService()
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    var picklistOptionsDict: [String: [(label: String, value: String)]] = [:]
    
    func createRecord(
        ofType objectType: String,
        withFields payload: [String: Any],
        onSuccess: ((String) -> Void)? = nil,
        onFailure: ((String) -> Void)? = nil
    ) async {
        print("Payload for create requests: \(payload)")
        let request = RestClient.shared.requestForCreate(withObjectType: objectType, fields: payload, apiVersion: nil)
        
        do {
            let response = try await RestClient.shared.send(request: request)
            if let resultDict = try response.asJson() as? [String: Any],
               let recordId = resultDict["id"] as? String {
                print("Record created successfully! ID: \(recordId)")
                onSuccess?(recordId)
            } else {
                onFailure?("Failed to parse response.")
            }
        } catch {
            print("🔥 Raw error: \(error)")
            
            if let restError = error as? NSError {
                print("NSError: \(restError)")
                print("UserInfo: \(restError.userInfo)")
                
                if let data = restError.userInfo["data"] as? Data {
                    print("📦 Data exists in error")
                    
                    if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                       let firstError = errorResponse.first,
                       let message = firstError["message"] as? String {
                        print("Salesforce Error Message: \(message)")
                        onFailure?(message)
                    } else {
                        let rawResponse = String(data: data, encoding: .utf8) ?? "Unable to decode"
                        print("Raw Salesforce Error: \(rawResponse)")
                        onFailure?("An unknown error occurred.")
                    }
                } else {
                    print("🚫 'data' not found in userInfo or not of type Data")
                    onFailure?("Unexpected error format.")
                }
            } else {
                print("❗️Error is not of type NSError")
                onFailure?(error.localizedDescription)
            }
        }
    }
    

        func patchRecord(
            ofType objectType: String,
            recordId: String,
            withFields payload: [String: Any],
            onSuccess: (() -> Void)? = nil,
            onFailure: ((String) -> Void)? = nil
        ) async {
            print("🔄 PATCH Payload for \(objectType) (\(recordId)): \(payload)")
            
            // ✅ Create PATCH request using RestClient
            let request = RestClient.shared.requestForUpdate(
                withObjectType: objectType,
                objectId: recordId,
                fields: payload,
                apiVersion: nil
            )
            
            do {
                // ✅ Send request
                let response = try await RestClient.shared.send(request: request)
                print("✅ PATCH Response: \(response)")
                onSuccess?()
            } catch {
                print("🔥 PATCH Error: \(error)")
                
                if let restError = error as? NSError {
                    print("NSError: \(restError)")
                    print("UserInfo: \(restError.userInfo)")
                    
                    if let data = restError.userInfo["data"] as? Data {
                        if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                           let firstError = errorResponse.first,
                           let message = firstError["message"] as? String {
                            print("Salesforce PATCH Error Message: \(message)")
                            onFailure?(message)
                        } else {
                            let rawResponse = String(data: data, encoding: .utf8) ?? "Unable to decode"
                            print("Raw Salesforce PATCH Error: \(rawResponse)")
                            onFailure?("An unknown error occurred.")
                        }
                    } else {
                        print("🚫 'data' not found in userInfo or not of type Data")
                        onFailure?("Unexpected error format.")
                    }
                } else {
                    print("❗️PATCH Error is not of type NSError")
                    onFailure?(error.localizedDescription)
                }
            }
        }
    
    func updateRecord(
        objectType: String,
        recordId: String,
        fields: [String: Any],
        onSuccess: ((String) -> Void)? = nil,
        onFailure: ((String) -> Void)? = nil
    ) async {
        let request = RestClient.shared.requestForUpdate(withObjectType: objectType, objectId: recordId, fields: fields, apiVersion: nil)

        do {
            let _ = try await RestClient.shared.send(request: request)
            onSuccess?(recordId)
        } catch {
            print("🔥 Raw error: \(error)")

            if let restError = error as? NSError {
                print("NSError: \(restError)")
                print("UserInfo: \(restError.userInfo)")

                if let data = restError.userInfo["data"] as? Data {
                    if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                       let firstError = errorResponse.first,
                       let message = firstError["message"] as? String {
                        onFailure?(message)
                    } else {
                        let rawResponse = String(data: data, encoding: .utf8) ?? "Unable to decode"
                        print("Raw Salesforce Error: \(rawResponse)")
                        onFailure?("An unknown error occurred.")
                    }
                } else {
                    onFailure?("Unexpected error format.")
                }
            } else {
                onFailure?(error.localizedDescription)
            }
        }
    }
    
    func fetchPicklistValues(objectName: String, fieldNames: [String]) async {
        let request = RestClient.shared.requestForDescribe(withObjectType: objectName, apiVersion: nil)
        do {
            let response = try await RestClient.shared.send(request: request)
            if let resultDict = try response.asJson() as? [String: Any],
               let fields = resultDict["fields"] as? [[String: Any]] {
                
                for fieldName in fieldNames {
                    if let targetField = fields.first(where: { ($0["name"] as? String) == fieldName }),
                       let picklistValues = targetField["picklistValues"] as? [[String: Any]] {
                        
                        let values = picklistValues.compactMap { item -> (label: String, value: String)? in
                            if let label = item["label"] as? String,
                               let value = item["value"] as? String {
                                return (label, value)
                            }
                            return nil
                        }
                        self.picklistOptionsDict[fieldName] = values
                        
                        print("Picklist values for \(fieldName):")
                        for (label, value) in values {
                            print("Field: \(fieldName) | Label: \(label), Value: \(value)")
                        }
                        
                    } else {
                        print("Field \(fieldName) not found or has no picklist values.")
                    }
                }
            } else {
                print("Unable to parse describe result.")
            }
        } catch {
            print("Error fetching describe metadata: \(error)")
        }
    }
    
    func fetchPicklistValuess(objectName: String, fieldAPIName: String) async {
        guard let recordTypeId = await fetchDefaultRecordTypeId(for: objectName) else {
            print("Failed to get Record Type ID")
            return
        }
        
        guard let accessToken = Defaults.accessToken,
              let instanceUrl = Defaults.instanceUrl else {
            print("Missing Salesforce credentials")
            return
        }
        
        let urlStr = "\(instanceUrl)/services/data/v59.0/ui-api/object-info/\(objectName)/picklist-values/\(recordTypeId)/\(fieldAPIName)"
        guard let url = URL(string: urlStr) else {
            print("Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "GET"
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let valuesArray = json["values"] as? [[String: Any]] {
                
                let values = valuesArray.compactMap { item -> (label: String, value: String)? in
                    if let label = item["label"] as? String,
                       let value = item["value"] as? String {
                        return (label, value)
                    }
                    return nil
                }
                
                self.picklistOptionsDict[fieldAPIName] = values
                print("✅ Picklist values for \(fieldAPIName): \(values)")
            } else {
                print("❌ Unable to parse picklist response.")
            }
        } catch {
            print("❌ Error fetching picklist values: \(error)")
        }
    }
    
    func fetchPicklistValuesForDoctor(objectName: String, fieldNames: [String]) async {
        let request = RestClient.shared.requestForDescribe(withObjectType: objectName, apiVersion: nil)
        do {
            let response = try await RestClient.shared.send(request: request)
            if let resultDict = try response.asJson() as? [String: Any],
               let fields = resultDict["fields"] as? [[String: Any]] {
                
                for fieldName in fieldNames {
                    if let targetField = fields.first(where: { ($0["name"] as? String) == fieldName }),
                       let picklistValues = targetField["picklistValues"] as? [[String: Any]] {
                        
                        let values = picklistValues.compactMap { item -> (label: String, value: String)? in
                            if let label = item["label"] as? String,
                               let value = item["value"] as? String {
                                return (label, value)
                            }
                            return nil
                        }
                        self.picklistOptionsDict[fieldName] = values
                        
                        print("Picklist values for \(fieldName):")
                        for (label, value) in values {
                            print("Field: \(fieldName) | Label: \(label), Value: \(value)")
                        }
                        
                    } else {
                        print("Field \(fieldName) not found or has no picklist values.")
                    }
                }
            } else {
                print("Unable to parse describe result.")
            }
        } catch {
            print("Error fetching describe metadata: \(error)")
        }
    }
    
    private func fetchDefaultRecordTypeId(for objectName: String) async -> String? {
        let accessToken = Defaults.accessToken
        let instanceUrl = Defaults.instanceUrl
        
        guard let token = accessToken, let url = instanceUrl else {
            print("❌ Missing token or instance URL")
            return nil
        }
        
        let urlStr = "\(url)/services/data/v59.0/ui-api/object-info/\(objectName)"
        print("🔗 Fetching from: \(urlStr)")
        
        guard let urlObj = URL(string: urlStr) else {
            print("❌ Invalid URL object")
            return nil
        }
        
        var request = URLRequest(url: urlObj)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let recordTypeId = json["defaultRecordTypeId"] as? String {
                print("✅ Got Record Type ID: \(recordTypeId)")
                return recordTypeId
            } else {
                print("❌ Failed to parse recordTypeId from JSON")
            }
        } catch {
            print("❌ Error fetching record type info: \(error)")
        }
        return nil
    }
    
    func fetchPicklistValuesForWhatAreYouDoingToday() async {
        let accessToken = Defaults.accessToken
        let instanceUrl = Defaults.instanceUrl
        
        guard let token = accessToken, let baseUrl = instanceUrl else {
            print("❌ Access token or instance URL is missing.")
            return
        }
        
        // ✅ Use the correct static Record Type ID
        let recordTypeId = "012000000000000AAA"
        let fieldName = "What_Are_You_Doing_Today__c"
        let urlStr = "\(baseUrl)/services/data/v59.0/ui-api/object-info/Attendance__c/picklist-values/\(recordTypeId)/\(fieldName)"
        
        guard let url = URL(string: urlStr) else {
            print("❌ Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Debug: log full raw response
            if let jsonString = String(data: data, encoding: .utf8) {
                print("🔍 Raw JSON response: \(jsonString)")
            }
            
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let valuesArray = json["values"] as? [[String: Any]] {
                
                let values: [(label: String, value: String)] = valuesArray.compactMap { item in
                    if let label = item["label"] as? String,
                       let value = item["value"] as? String {
                        return (label, value)
                    }
                    return nil
                }
                
                CreateRequestWebService.shared.picklistOptionsDict[fieldName] = values
                
                print("✅ Picklist Values for \(fieldName):")
                values.forEach { print("• \($0.label) = \($0.value)") }
            } else {
                print("❌ Failed to parse picklist values.")
            }
            
        } catch {
            print("❌ Network or decoding error: \(error)")
        }
    }
}

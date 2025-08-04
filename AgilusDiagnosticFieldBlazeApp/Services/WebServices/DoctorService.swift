//
//  DoctorService.swift
//  FieldBlaze
//
//  Created by Sakshi on 18/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation
import SalesforceSDKCore

class DoctorService {
    let webRequest = BaseWebService()
    let endPoint = EndPoints()
    
    func getAllDoctor(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = """
            SELECT Id, Name, PI_Visit_Plan__c, PI_Specilization__c, PI_Gender__c, RE_HQ__c, Client_Code__c, RecordTypeId, Description, OwnerId, 
            Type, Type__c, PH_Mobile_Number__c, Geolocation__Latitude__s, Geolocation__Longitude__s, Phone, 
            BillingStreet, BillingCity, BillingState, BillingCountry, BillingPostalCode, 
            Owner.Id, Owner.Name FROM Account ORDER BY CreatedDate DESC NULLS LAST
            """
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v62.0")
            
            do {
                let response: RestResponse = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse {
                    print("🌐 HTTP Status Code: \(urlResponse.statusCode)")
                    if urlResponse.statusCode == 401 {
                        DispatchQueue.main.async { Utility.logoutAction() }
                        outerClosure("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                        return
                    }
                }
                
                // Debug raw response
                if let rawString = try? response.asString() {
                    print("🔍 Raw Response:\n\(rawString)")
                }
                
                if let jsonObject = try response.asJson() as? [String: Any] {
                    print("✅ Successfully parsed JSON")
                    outerClosure(nil, jsonObject, .success)
                } else {
                    print("❌ Invalid JSON format")
                    outerClosure("Invalid JSON format", nil, .error)
                }
                
            } catch {
                print("❌ Network/SDK Error: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
    
//    func getAllDoctor(outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
//        Task {
//            let soqlQuery = """
//            SELECT Id, Name, PI_Visit_Plan__c, RecordTypeId, Gender__c, Description, PI_Specilization__c,
//            Doctor_T_code__c, PH_Mobile_Number__c, Email__c, RE_HQ__c, PI_Division__c, OwnerId, Type, Type__c,
//            Geolocation__Latitude__s, Geolocation__Longitude__s, Phone, PI_Client_Category__c, BillingStreet,
//            BillingCity, BillingState, BillingCountry, BillingPostalCode, Owner.Id, Owner.Name
//            FROM Account ORDER BY CreatedDate DESC NULLS LAST
//            """
//            
//            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v62.0")
//            
//            do {
//                let response: RestResponse = try await RestClient.shared.send(request: request)
//                
//                // ✅ Log HTTP Status
//                if let urlResponse = response.urlResponse as? HTTPURLResponse {
//                    print("🌐 HTTP Status Code: \(urlResponse.statusCode)")
//                    if urlResponse.statusCode == 401 {
//                        DispatchQueue.main.async { Utility.logoutAction() }
//                        outerClosure("Unauthorized. Redirecting to login.", nil, .tokenExpired)
//                        return
//                    }
//                }
//                
//                // ✅ Log Raw Salesforce Response
//                if let rawResponse = String(data: response.data, encoding: .utf8) {
//                    print("🔍 Raw Salesforce Response:\n\(rawResponse)")
//                } else {
//                    print("⚠️ Unable to decode raw response")
//                }
//                
//                // ✅ Parse JSON
//                if let jsonObject = try response.asJson() as? [String: Any] {
//                    print("✅ Parsed JSON Successfully: \(jsonObject.keys)")
//                    outerClosure(nil, jsonObject, .success)
//                } else {
//                    print("❌ Invalid JSON format returned from Salesforce")
//                    outerClosure("Invalid JSON format", nil, .error)
//                }
//                
//            } catch {
//                // ✅ Catch network or SDK errors
//                print("❌ Network/SDK Error while fetching doctors: \(error.localizedDescription)")
//                outerClosure(error.localizedDescription, nil, .error)
//            }
//        }
//    }
    
    func getAllCustomerDetails(id : String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, IsDeleted, MasterRecordId, Name, Type, ParentId, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, BillingLatitude, BillingLongitude, BillingGeocodeAccuracy, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingGeocodeAccuracy, Phone, Fax, AccountNumber, Website, Sic, Industry, AnnualRevenue, NumberOfEmployees, Ownership, TickerSymbol, Description, Rating, Site, OwnerId, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, LastActivityDate, LastViewedDate, LastReferencedDate, IsPartner, IsCustomerPortal, ChannelProgramName, ChannelProgramLevelName, Jigsaw, JigsawCompanyId, AccountSource, DunsNumber, Tradestyle, NaicsCode, NaicsDesc, YearStarted, SicDesc, DandbCompanyId, PI_SLA__c, RE_Zone__c, TX_Email__c, TX_First_Name__c, TX_Last_Name__c, TX_PAN__c, TX_GST__c, TX_Customer_Code__c, IMG_Customer_Profile_Image__c, CB_SameAsBilling__c, PH_Alternate_Mobile__c, PH_WhatsApp_Number__c, TX_Device_Name__c, CB_Is_Active__c, GE_Customer_Geolocation__Latitude__s, GE_Customer_Geolocation__Longitude__s, GE_Customer_Geolocation__c, CB_Is_Primary__c, PI_Payment_Terms__c, RE_Price_Book__c FROM Account WHERE Id = '\(id)'"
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
    
    func getUserDetails(id : String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name, PH_Mobile_Number__c, Email__c, BillingCity, BillingState, BillingPostalCode, BillingCountry  FROM Account where  OwnerId ='\(Defaults.userId ?? EMPTY)'"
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
    
    func getParentIDAccount(completion: @escaping (_ errorMessage: String?, _ accounts: [(id: String, name: String)]?, _ status: ResponseStatus) -> Void) {
        Task {
            let soqlQuery = "SELECT Id, Name FROM Account"
            print("SOQL Query: \(soqlQuery)")
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v61.0")

            do {
                let response: RestResponse = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse {
                    let statusCode = urlResponse.statusCode
                    print("HTTP Status Code: \(statusCode)")
                    
                    if statusCode == 401 {
                        DispatchQueue.main.async {
                            Utility.logoutAction()
                        }
                        completion("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                        return
                    }
                }

                guard let jsonObject = try response.asJson() as? [String: Any],
                      let records = jsonObject["records"] as? [[String: Any]] else {
                    completion("Invalid JSON structure", nil, .error)
                    return
                }

                let results: [(id: String, name: String)] = records.compactMap { record in
                    guard let id = record["Id"] as? String,
                          let name = record["Name"] as? String else { return nil }
                    return (id, name)
                }

                completion(nil, results, .success)

            } catch {
                print("❌ Error in getParentIDAccount: \(error.localizedDescription)")
                completion(error.localizedDescription, nil, .error)
            }
        }
    }
    
    func getHeadQuarters(completion: @escaping (_ errorMessage: String?, _ accounts: [(id: String, name: String)]?, _ status: ResponseStatus) -> Void) {
        Task {
            let soqlQuery = "SELECT Id, Name FROM HQ__c"
            print("SOQL Query: \(soqlQuery)")
            
            let request = RestClient.shared.request(forQuery: soqlQuery, apiVersion: "v61.0")

            do {
                let response: RestResponse = try await RestClient.shared.send(request: request)
                
                if let urlResponse = response.urlResponse as? HTTPURLResponse {
                    let statusCode = urlResponse.statusCode
                    print("HTTP Status Code: \(statusCode)")
                    
                    if statusCode == 401 {
                        DispatchQueue.main.async {
                            Utility.logoutAction()
                        }
                        completion("Unauthorized. Redirecting to login.", nil, .tokenExpired)
                        return
                    }
                }

                guard let jsonObject = try response.asJson() as? [String: Any],
                      let records = jsonObject["records"] as? [[String: Any]] else {
                    completion("Invalid JSON structure", nil, .error)
                    return
                }

                let results: [(id: String, name: String)] = records.compactMap { record in
                    guard let id = record["Id"] as? String,
                          let name = record["Name"] as? String else { return nil }
                    return (id, name)
                }

                completion(nil, results, .success)

            } catch {
                print("❌ Error in getParentIDAccount: \(error.localizedDescription)")
                completion(error.localizedDescription, nil, .error)
            }
        }
    }
    
    func sendSalesOrder(param: [String: Any], outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        guard let instanceUrl = Defaults.instanceUrl else {
            outerClosure("Invalid instance URL", nil, .error)
            return
        }
        let path = endPoint.CREATE_SALES_ORDER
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
    
    func getAllOrders(accountId: String, outerClosure: @escaping ((String?, [String: Any]?, ResponseStatus) -> ())) {
        Task {
            let soqlQuery = "SELECT Id, Name, DA_Order_Date__c, DA_Order_Delivery_Date__c, Billing_Address_Country__c, Billing_Address_State__c, Billing_Address__c, Billing_Address_Street__c, Billing_Address_Postal_Code__c, Shipping_Address_Country__c, Shipping_Address_State__c, Shipping_Address_City__c, Shipping_Address_Street__c, Shipping_Address_Postal_Code__c, Scheme_Code__c, RE_Account__c, RE_Account__r.Id, RE_Account__r.Name, Sales_Person__c, Sales_Person__r.Name, RE_Price_Book__c, RE_Price_Book__r.Name, Total_Amount__c, Total_amount_After_Discount__c, Total_Amount_with_GST__c, (SELECT Id, CU_Total_Price__c, RE_Product__c, CU_Amount_with_GST__c, CU_Amount_After_Discount__c, CU_Amount__c, PI_Discount__c, CU_Discount_Amount__c, NU_Quantity__c, CU_List_Price__c, CU_Sales_Price__c, Scheme_Code__c FROM Sales_Order_Line_Items__r) FROM Sales_Order__c ORDER BY CreatedDate DESC NULLS LAST"
            print("SOQL Query: \(soqlQuery)")
            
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
                print("Error fetching orders: \(error.localizedDescription)")
                outerClosure(error.localizedDescription, nil, .error)
            }
        }
    }
}


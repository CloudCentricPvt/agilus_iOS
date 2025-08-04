//
//  HttpClient.swift
//  FRATELLI
//
//  Created by Sakshi on 21/10/24.
//

import Foundation
import UIKit

enum httpError : Error {
    case jsonDecoding
    case noData
    case nonSuccessStatusCode
    case serverError
    case emptyCollection
    case emptyObject
}

class HttpClient {
    static let shared: HttpClient = HttpClient()
    private init() {}
    
    func performOperation<T:Decodable>(request: URLRequest, response: T.Type,
                                       completionHandler:
                                       @escaping(T?, Error?)->Void) {
        URLSession.shared.dataTask(with: request) { serverData, serverResponse, serverError in
            guard serverError == nil else { return completionHandler(nil,httpError.serverError) }
            
            guard let httpStausCode = (serverResponse as? HTTPURLResponse)?.statusCode,
                  (200...299).contains(httpStausCode) else {
                return completionHandler(nil, httpError.nonSuccessStatusCode)
            }
            guard serverData?.isEmpty == false else {
                return completionHandler(nil,httpError.noData)
            }
            
            do {
                let result = try JSONDecoder().decode(response.self, from: serverData!)
                completionHandler(result,nil)
            } catch {
                completionHandler(nil,error)
            }
        }.resume()
    }
}


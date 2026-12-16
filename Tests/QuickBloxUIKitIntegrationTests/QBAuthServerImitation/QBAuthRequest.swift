//
//  QBAuthRequest.swift
//  QuickbloxTestsApp
//
//  Created by Injoit on 31.08.2022.
//  Copyright © 2022 QuickBlox. All rights reserved.
//

import Foundation

enum QBAuthRequestKey: String {
    case authKey = "auth_key"
    case appId = "application_id"
    case timestamp
    case nonce
    case signature
    case login
    case password
    case user
    case userLogin = "user[login]"
    case userPassword = "user[password]"
}

struct QBAuthRequest {
    enum QBAuthRequestMethod {
        case post(_ body: Data, _ token: String? = nil)
        case delete(_ token: String, _ id: String? = nil)
    }
    
    enum QBAuthRequestName: String {
        case session
        case users
        case login
    }
    
    private enum HTTPMethod: String {
        case POST, DELETE
    }
    
    private struct ErrorDescription {
        static let url = "`URL` cannot be formed with the path"
    }
    
    private static func request(withName name: String,
                                endpoint: String,
                                id: String? = nil) throws -> URLRequest {
        var path = endpoint + "/" + name
        if let id = id {
            path += "/" + id
        }
        
        guard let url = URL(string: path) else {
            throw QBAuthError.internal(errorMessage: ErrorDescription.url)
        }
        
        var request = URLRequest(url: url)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        return request
    }
    
    static func create(request: QBAuthRequestName,
                       method: QBAuthRequestMethod,
                       endpoint: String) throws -> URLRequest {
        
        switch method {
        case .post( let body, let token):
            var request = try QBAuthRequest.request(withName: request.rawValue,
                                                    endpoint: endpoint)
            if let token = token {
                request.addValue(token, forHTTPHeaderField: "QB-Token")
            }
            request.httpMethod = HTTPMethod.POST.rawValue
            request.httpBody = body
            return request
        case .delete(let token, let id):
            var request = try QBAuthRequest.request(withName: request.rawValue,
                                                    endpoint: endpoint,
                                                    id: id)
            request.addValue(token, forHTTPHeaderField: "QB-Token")
            request.httpMethod = HTTPMethod.DELETE.rawValue
            return request
        }
    }
}

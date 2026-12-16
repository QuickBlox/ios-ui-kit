//
//  QBAuthServerImitation.swift
//  QuickbloxTestsApp
//
//  Created by Injoit on 29.08.2022.
//  Copyright © 2022 QuickBlox. All rights reserved.
//

import Foundation

struct QBAuthServerImitation {
    private typealias QBAuthTaskCompletion = (Data?, URLResponse?, Error?) -> Void
    private typealias QBAuthTaskSuccess = (Data, HTTPURLResponse) -> Void
    private typealias QBAuthTaskFailure = (QBAuthError) -> Void
    
    let appId: UInt
    let authKey, authSecret, accountKey, apiEndpoint: String
    
    private let session = URLSession.shared
    
    init(appId: UInt,
         authKey: String,
         authSecret: String,
         accountKey: String,
         apiEndpoint: String) {
        self.appId = appId
        self.authKey = authKey
        self.authSecret = authSecret
        self.accountKey = accountKey
        self.apiEndpoint = apiEndpoint
    }
    
    func createToken(_ user: (login: String, password: String)? = nil) async throws -> String {
        var params: [QBAuthRequestKey: Any] = [
            .authKey: authKey,
            .appId: String(appId),
            .timestamp: String(Int(Date().timeIntervalSince1970)),
            .nonce: String(arc4random() % 1000)
        ]
        
        if let user = user {
            params[.user] = [
                QBAuthRequestKey.login.rawValue: user.login,
                QBAuthRequestKey.password.rawValue: user.password
            ]
        }
        
        let httpBody = try QBAuthParamsSerializer.data(for: params,
                                                       authSecret: authSecret)
        
        let request = try QBAuthRequest.create(request: .session,
                                               method: .post(httpBody),
                                               endpoint: apiEndpoint)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let result = try JSONDecoder().decode(QBAuthSessionResult.self,
                                              from: data)
        return result.session.token
    }
}

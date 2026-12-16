//
//  QBAuthParamsSerializer.swift
//  QuickbloxTestsApp
//
//  Created by Injoit on 02.09.2022.
//  Copyright © 2022 QuickBlox. All rights reserved.
//

import Foundation
import CryptoKit



struct QBAuthParamsSerializer {
    static func data(for parameters: [QBAuthRequestKey: Any],
                     authSecret: String? = nil) throws -> Data {
        var json = [String: Any]()
        for (key, value) in parameters {
            json[key.rawValue] = value
        }
        
        guard let authSecret = authSecret else {
            return try JSONSerialization.data(withJSONObject: json,
                                              options: .prettyPrinted)
        }
        
        var stringParams = ""
        
        for key in json.keys.sorted() {
            guard let value = json[key] as? String else {
                continue
            }
            
            stringParams += key + "=" + value + "&"
        }
        
        if let user = parameters[.user] as? [String: String],
           let login = user[QBAuthRequestKey.login.rawValue],
           let password = user[QBAuthRequestKey.password.rawValue] {
            let userLogin = QBAuthRequestKey.userLogin.rawValue
            stringParams += userLogin + "=" + login + "&"
            let userPassword = QBAuthRequestKey.userPassword.rawValue
            stringParams += userPassword + "=" + password + "&"
        }
        
        stringParams.removeLast()
        
        guard let data = stringParams.data(using: .utf8) else {
            throw QBAuthError.internal(errorMessage: "Data is not available")
        }
        
        guard let secretData = authSecret.data(using: .utf8) else {
            throw QBAuthError.internal(errorMessage: "Secret is not available")
        }
        
        let key = SymmetricKey(data: secretData)
        let authenticationCode = HMAC<Insecure.SHA1>.authenticationCode(for: data, using: key)
        
        let signature = Data(authenticationCode).map({
            String(format: "%02hhx", $0)
        }).joined()
        
        json[QBAuthRequestKey.signature.rawValue] = signature
        
        return try JSONSerialization.data(withJSONObject: json,
                                          options: .prettyPrinted)
    }
}
    

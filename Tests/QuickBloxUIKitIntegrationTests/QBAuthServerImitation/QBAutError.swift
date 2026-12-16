//
//  QBAuthError.swift
//  QuickbloxTestsApp
//
//  Created by Injoit on 31.08.2022.
//  Copyright © 2022 QuickBlox. All rights reserved.
//

import Foundation

enum QBAuthError: Error {
    case response(errorMessage: String)
    case `internal`(errorMessage: String)
}

extension QBAuthError {
    init(_ code: Int, _ data: Data) throws {
        let error = try JSONDecoder().decode(QBAuthResponseError.self,
                                             from: data)
        let description = "Status code: \(code). Reason: \(error.description)"
        
        self = .response(errorMessage: description)
    }
}

struct QBAuthResponseError: Decodable {
    let description: String
    
    private enum CodingKeys: String, CodingKey {
        case errors, base
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let errors = try? container.decode([String].self, forKey: .errors)
        let errorsInfo = try? container.decode([String: [String]].self, forKey: .errors)
        
        if let errors = errors {
            description = errors.joined(separator: ", ")
        } else if let errorsInfo = errorsInfo {
            if let base = errorsInfo[CodingKeys.base.rawValue] {
                description = base.joined(separator: ", ")
                return
            }
            
            var description = ""
            for (key, value) in errorsInfo {
                let subdescription = value.joined(separator: ", ")
                description += " \(key): \(subdescription)."
            }
            
            self.description = description
        } else {
            description = "Undefined error"
        }
    }
}

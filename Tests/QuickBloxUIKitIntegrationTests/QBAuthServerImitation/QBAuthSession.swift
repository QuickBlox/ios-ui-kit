//
//  QBAuthSession.swift
//  QuickbloxTestsApp
//
//  Created by Injoit on 04.09.2022.
//  Copyright © 2022 QuickBlox. All rights reserved.
//

import Foundation

struct QBAuthSessionResult: Decodable {
    let session: QBAuthSession
    
    private enum CodingKeys: String, CodingKey {
        case session
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        session = try container.decode(QBAuthSession.self, forKey: .session)
    }
}

struct QBAuthSession: Decodable {
    let id: Int
    let token: String
    let userId: Int
    
    var description: String {
        return """
            "id: \(id),
            userId: \(userId),
            token: \(token)
            """
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, token, userId = "user_id"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        token = try container.decode(String.self, forKey: .token)
        userId = try container.decode(Int.self, forKey: .userId)
    }
}

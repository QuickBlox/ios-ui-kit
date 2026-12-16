//
//  ForwardRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxData

public struct ForwardRoute: Navigation.Route {
    public let id: String
    public let messages: [QuickBloxData.Message]
    
    public init(with messages: [QuickBloxData.Message]) {
        self.id = "navigation.destination:forward-messages"
        self.messages = messages
    }
    
    public func build() -> ForwardView {
        ForwardView(messages: messages)
    }
}

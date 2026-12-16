//
//  DialogRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 05.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxData

public struct GroupDialogRoute: Navigation.Route {
    public let id: String
    public let name: String
    
    public init(with dialogId: String, name: String) {
        self.id = dialogId
        self.name = name
    }
    
    @ViewBuilder
    public func build() -> GroupDialogView {
        GroupDialogView(dialogId: id, name: name)
    }
}

public struct PrivateDialogRoute: Navigation.Route {
    public let id: String
    public let name: String
    
    public init(with dialogId: String, name: String) {
        self.id = dialogId
        self.name = name
    }
    
    @ViewBuilder
    public func build() -> PrivateDialogView {
        PrivateDialogView(dialogId: id, name: name)
    }
}

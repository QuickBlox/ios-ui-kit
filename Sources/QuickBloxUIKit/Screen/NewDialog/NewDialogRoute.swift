//
//  NewDialogRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 22.02.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxDomain

public struct NewDialogRoute: Navigation.Route {
    
    public let id: String
    public let type: QuickBloxDomain.DialogType
    
    public func build() -> NewDialogView {
        NewDialogView(type: type)
    }
}

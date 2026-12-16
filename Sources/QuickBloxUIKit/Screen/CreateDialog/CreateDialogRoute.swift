//
//  CreateDialogRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 09.02.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain

public struct CreateDialogRoute: Navigation.Route {
    
    public let id: String
    public let type: QuickBloxDomain.DialogType
    public let name: String
    
    public func build() -> CreateDialogView {
        return CreateDialogView(type: type, name: name)
    }
}

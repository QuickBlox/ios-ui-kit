//
//  EmptyDialogRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 22.02.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI


public struct EmptyDialogRoute: Navigation.Route {
    public let id: String
    
    @ViewBuilder
    public func build() -> EmptyDialogView {
        EmptyDialogView()
    }
}

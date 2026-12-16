//
//  DialogListRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 26.09.2025.
//  Copyright © 2025 QuickBlox. All rights reserved.
//

import SwiftUI

// TODO: Use QuickBloxDomain to impliment Repository initialization
import QuickBloxData

public struct DialogListRoute: Navigation.Route {
    public let id: String
    
    @ViewBuilder
    public func build() -> DialogsView {
        DialogsView()
    }
}

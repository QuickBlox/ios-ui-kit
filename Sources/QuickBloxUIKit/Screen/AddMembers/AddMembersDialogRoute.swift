//
//  AddMembersDialogRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import Foundation

import QuickBloxData

public struct AddMembersDialogRoute: Navigation.Route {
    public let id: String
    public let dialog: QuickBloxData.Dialog
    
    public init(with dialog: QuickBloxData.Dialog) {
        self.id = dialog.id
        self.dialog = dialog
    }
    
    public func build() -> AddMembersDialogView {
        AddMembersDialogView(dialog)
    }
}

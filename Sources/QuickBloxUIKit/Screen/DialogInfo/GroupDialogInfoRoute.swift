//
//  GroupDialogInfoRoute.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxData

public struct GroupDialogInfoRoute: Navigation.Route {
    public let id: String
    public let dialog: QuickBloxData.Dialog
    
    public init(with dialog: QuickBloxData.Dialog) {
        self.id = dialog.id
        self.dialog = dialog
    }
    
    public func build() -> GroupDialogInfoView {
        GroupDialogInfoView(dialog)
    }
}

public struct GroupDialogNonEditInfoRoute: Navigation.Route {
    public let id: String
    public let dialog: QuickBloxData.Dialog
    
    public init(with dialog: QuickBloxData.Dialog) {
        self.id = dialog.id
        self.dialog = dialog
    }
    
    public func build() -> GroupDialogNonEditInfoView {
        GroupDialogNonEditInfoView(dialog)
    }
}

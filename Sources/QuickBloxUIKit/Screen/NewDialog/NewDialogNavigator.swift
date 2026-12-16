//
//  NewDialogNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 05.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxData

open class NewDialogNavigator {
    open func moveBack() {
        Navigation.dismissSheet()
    }
    
    open func moveToCreate(dialog: QuickBloxData.Dialog) {
        Navigation.selectSheetDetail(.createDialog(with: dialog.type, name: dialog.name))
    }
}

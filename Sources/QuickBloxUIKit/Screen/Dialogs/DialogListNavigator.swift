//
//  DialogListNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 25.09.2025.
//  Copyright © 2025 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData

open class DialogListNavigator {
    open func moveBack() {
        Navigation.moveBack()
    }
    
    open func moveToCreate(dialog type: DialogType) {
        switch type {
        case .private:
            let type: QuickBloxDomain.DialogType = .private
            Navigation.selectSheet(.createDialog(with: type, name: ""))
        default:
            Navigation.selectSheet(.newDialog(with: type))
        }
    }
    
    open func move(to dialog: QuickBloxData.Dialog) {
        switch dialog.type {
        case .group:
            Navigation.selectDetail(.groupDialog(with: dialog.id, name: dialog.name))
        case .private:
            Navigation.selectDetail(.privateDialog(with: dialog.id, name: dialog.name))
        default:
            Navigation.selectDetail(.emptyDialog)
        }
    }
}

//
//  DialogNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxData

open class DialogNavigator {
    open func moveToInfo(_ dialog: QuickBloxData.Dialog) {
        switch dialog.type {
        case .group:
            if dialog.isOwnedByCurrentUser {
                move(to: .groupDialogInfo(with: dialog))
            } else {
                move(to: .groupDialogNonEditInfo(with: dialog))
            }
        case .private:
            move(to: .privateDialogInfo(with: dialog))
        default:
            move(to: .emptyDialog)
        }
    }
    
    open func moveToForward(messages: [QuickBloxData.Message]) {
        move(to: .forwardMessages(messages: messages))
    }
    
    open func move(to destination: Navigation.Destination) {
        if Navigation.Device.isPhone {
            Navigation.selectDetail(destination)
            return
        }
        
        Navigation.selectSheet(destination)
    }
}

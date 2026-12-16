//
//  RemoveMembersNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxData

open class RemoveMembersNavigator {
    open func moveBack() {
        Navigation.moveBack()
    }
    
    open func moveToAddMembers(dialog: QuickBloxData.Dialog) {
        move(to: .addingDialogMembers(for: dialog))
    }
    
    open func move(to destination: Navigation.Destination) {
        if Navigation.Device.isPhone {
            Navigation.selectDetail(destination)
            return
        }
        
        Navigation.selectSheetDetail(destination)
    }
}

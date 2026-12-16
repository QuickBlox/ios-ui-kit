//
//  DialogInfoNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 18.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import QuickBloxData

open class DialogInfoNavigator {
    open func moveBack() {
        if Navigation.Device.isPhone {
            Navigation.moveBack()
            return
        }
        
        Navigation.dismissSheet()
    }
    
    open func moveToRoot() {
        if Navigation.Device.isPhone {
            Navigation.moveToRoot()
            return
        }
        
        Navigation.dismissSheet()
        Navigation.selectDetail(.emptyDialog)
    }
    
    open func moveToRemoveMembers(dialog: QuickBloxData.Dialog) {
        move(to: .removingDialogMembers(for: dialog))
    }
    
    open func move(to destination: Navigation.Destination) {
        if Navigation.Device.isPhone {
            Navigation.selectDetail(destination)
            return
        }
        
        Navigation.selectSheet(destination)
    }
}

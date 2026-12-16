//
//  ForwardNavigator.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 17.03.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import Foundation

open class ForwardNavigator {
    open func moveBack() {
        if Navigation.Device.isPhone {
            Navigation.moveBack()
            return
        }
        
        Navigation.dismissSheet()
    }
}

//
//  EmptyDialogView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 22.02.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI

public struct EmptyDialogView: View {
    let settings = QuickBloxUIKit.settings.dialogsScreen
    let dialogSettings = QuickBloxUIKit.settings.dialogScreen
    
    public var body: some View {
        ZStack {
            dialogSettings.contentBackgroundColor.ignoresSafeArea()
            if dialogSettings.backgroundImage != nil {
                dialogSettings.backgroundImage?
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFill()
                    .foregroundColor(dialogSettings.backgroundImageColor)
                    .opacity(0.8)
                    .edgesIgnoringSafeArea(.all)
            }
            
            Text(settings.selectDialog)
                .font(settings.itemsIsEmptyFont)
                .foregroundColor(settings.itemsIsEmptyColor)
        }
    }
}

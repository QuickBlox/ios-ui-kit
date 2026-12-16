//
//  DialogTypeView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 30.03.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData

public struct DialogTypeView: View {
    public enum ActionType {
        case createDialog(DialogType)
        case cancel
    }
    
    private var settings = QuickBloxUIKit.settings.dialogTypeScreen
    
    @State private var presentCreateDialog: Bool = false
    @State private var presentNewDialog: Bool = false
    
    @State private var selectedSegment: DialogType?
    var dialogTypeBar: DialogTypeBar?
    
    public let onAction: (ActionType) -> Void
    
    public init(onAction: @escaping (ActionType) -> Void) {
        self.onAction = onAction
    }
    
    public var body: some View {
        container()
    }
    
    @ViewBuilder
    private func container() -> some View {
        VStack {
            VStack {
                DialogTypeHeaderView(onClose: {
                    onAction(.cancel)
                })
                
                dialogTypeBar ??
                DialogTypeBar(selectedSegment: $selectedSegment)
            }.background(settings.header.backgroundColor)
            
            Spacer().materialModifier()
        }
        .onChange(of: selectedSegment, perform: { selectedType in
            guard let selectedType = selectedType else { return }
            onAction(.createDialog(selectedType))
            selectedSegment = nil
        })
        .onAppear {
            selectedSegment = nil
        }
    }
}

public struct DialogTypeHeaderView: View {
    public var settings = QuickBloxUIKit.settings.dialogTypeScreen
    
    public var onClose: () -> Void
    
    public var body: some View {
        ZStack {
            HStack {
                Text(settings.header.title.text)
                    .font(settings.header.title.font)
                    .foregroundColor(settings.header.title.color)
            }
            HStack {
                Spacer()
                Button {
                    onClose()
                } label: {
                    if let title = settings.header.rightButton.title {
                        Text(title).foregroundColor(settings.header.rightButton.color)
                    } else {
                        settings.header.rightButton.image
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(settings.header.rightButton.scale)
                            .tint(settings.header.rightButton.color)
                            .padding(settings.header.rightButton.padding)
                    }
                }
                .padding(.trailing)
                .frame(width: settings.header.rightButton.frame?.width,
                       height: settings.header.rightButton.frame?.height)
            }
            VStack {
                Spacer()
                Separator(isLastRow: true)
            }
        }
        .frame(height: settings.header.height)
        .background(settings.header.backgroundColor)
    }
}

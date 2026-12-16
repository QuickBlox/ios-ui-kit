//
//  ForwardView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 06.11.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData

public struct ForwardView: View {
    @State public var settings
    = QuickBloxUIKit.settings.addMembersScreen
    
    @StateObject private var viewModel: ForwardViewModel

    @State private var isForwardFailedPresented: Bool = false
    
    public init(messages: [QuickBloxData.Message],
                factory: ViewModelFactory = Factory.viewModel) {
        let viewModel = factory.makeForwardViewModel(with: messages)
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        container()
    }
    
    @ViewBuilder
    private func container() -> some View {
        ZStack {
            VStack(spacing: 0) {
                SelectDialogsListView()
                
                ForwardInputView()
                    .background(settings.backgroundColor)
                    .overlay(Divider(), alignment: .top)
            }
        }
        .modifier(ForwardHeader(onDismiss: {
            viewModel.navigator.moveBack()
        }))
        
        .onChange(of: viewModel.forwardInfo.result, perform: { forwardResult in
            if forwardResult == .success {
                viewModel.navigator.moveBack()
            } else {
                isForwardFailedPresented = true
            }
        })
        
        .if(isForwardFailedPresented == true, transform: { view in
            view.forwardFailureAlert(isPresented: $isForwardFailedPresented)
        })
        
        .environmentObject(viewModel)
        .onAppear {
            viewModel.getDialogs()
        }
        .onDisappear {
            viewModel.unsync()
        }
    }
}

struct ForwardHeaderToolbarContent: ToolbarContent {
    
    private var settings = QuickBloxUIKit.settings.addMembersScreen.header
    
    let onDismiss: () -> Void
    
    public init(
        onDismiss: @escaping () -> Void) {
            self.onDismiss = onDismiss
        }
    
    public var body: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                onDismiss()
            } label: {
                Text("Cancel")
                    .foregroundColor(settings.leftButton.color)
            }
        }
    }
}

public struct ForwardHeader: ViewModifier {
    private var settings = QuickBloxUIKit.settings.addMembersScreen.header
    
    let onDismiss: () -> Void
    
    public init(
        onDismiss: @escaping () -> Void) {
            self.onDismiss = onDismiss
        }
    
    public func body(content: Content) -> some View {
        content.toolbar {
            ForwardHeaderToolbarContent(onDismiss: onDismiss)
        }
        .navigationTitle("Forward")
        .navigationBarTitleDisplayMode(settings.displayMode)
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(settings.isHidden)
        .toolbarBackground(settings.backgroundColor,for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

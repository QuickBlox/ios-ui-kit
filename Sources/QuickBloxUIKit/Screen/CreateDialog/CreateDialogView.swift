//
//  CreateDialogView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 29.03.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData

public struct CreateDialogView: View {
    let settings = QuickBloxUIKit.settings.createDialogScreen
    
    @Environment(\.isSearching) private var isSearching: Bool
    
    @StateObject private var viewModel: CreateDialogViewModel
    
    public init(type: QuickBloxDomain.DialogType, name: String, factory: ViewModelFactory = Factory.viewModel) {
        let viewModel = factory.makeCreateDialogViewModel(with: type, name: name)
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        container()
            .onViewDidLoad {
                viewModel.syncUsers()
            }
    }
    
    @ViewBuilder
    private func container() -> some View {
        ZStack {
            settings.backgroundColor.ignoresSafeArea()
            
            UserListView(viewModel: viewModel,
                         content: { item, isSelected, onSelect in
                UserRow(item, isSelected: isSelected, onTap: onSelect)
            }, onNext: {
                viewModel.getNextUsers()
            })
        }
        
        .disabled(viewModel.isProcessing == true)
        .if(viewModel.isProcessing == true) { view in
            view.overlay() {
                CustomProgressView()
            }
        }
        
        .modifier(CreateDialogHeader(onDismiss: {
            viewModel.navigator.moveBack()
        }, onTapCreate: {
            viewModel.createDialog()
        }, disabled: viewModel.selected.isEmpty || viewModel.isProcessing))
    }
}

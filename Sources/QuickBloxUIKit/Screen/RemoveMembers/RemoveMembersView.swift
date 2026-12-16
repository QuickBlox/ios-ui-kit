//
//  RemoveMembersView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 21.04.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData

public struct RemoveMembersView: View {
    @State public var settings = QuickBloxUIKit.settings.membersScreen
    
    @Environment(\.isSearching) private var isSearching: Bool
    
    @StateObject private var viewModel: MembersDialogViewModel
    @State var isAlertPresented: Bool = false
    
    @available(*, deprecated, message: "Use init(_:factory:settings:) instead.")
    init(viewModel: MembersDialogViewModel,
         settings: MembersScreenSettings
         = QuickBloxUIKit.settings.membersScreen) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.settings = settings
    }
    
    init(_ dialog: QuickBloxData.Dialog,
         factory: ViewModelFactory = Factory.viewModel,
         settings: MembersScreenSettings
         = QuickBloxUIKit.settings.membersScreen) {
        let viewModel = factory.makeRemoveMembersDialogViewModel(with: dialog)
        _viewModel = StateObject(wrappedValue: viewModel)
        self.settings = settings
    }
    
    public var body: some View {
        container()
    }
    
    @ViewBuilder
    private func container() -> some View {
        ZStack {
            settings.backgroundColor.ignoresSafeArea()
            
            RemoveUserListView(items: viewModel.displayed,
                               isAdmin: viewModel.dialog.isOwnedByCurrentUser,
                               ownerId: viewModel.dialog.ownerId,
                               onSelect: { item in
                // action Select Item
                if viewModel.dialog.participantsIds.contains(where: { $0 == item.id }) == false {
                    return
                }
                viewModel.selectedUser = item
                isAlertPresented.toggle()
            }, onAppearItem: { itemId in
                // action On Appear Item
            }, onNext: {
                viewModel.getNextUsers()
            }).blur(radius: isAlertPresented ? settings.blurRadius : 0.0)
        }
        
        .removeUserAlert(isPresented: $isAlertPresented,
                         name: viewModel.selectedUser?.name ?? "",
                         onCancel: {
            viewModel.selectedUser = nil
        }, onTap: {
            viewModel.removeUserFromDialog()
        })
        
        .modifier(MembersHeader(onAdd: {
            viewModel.navigator.moveToAddMembers(dialog: viewModel.dialog)
        }))
        
        .disabled(viewModel.isProcessing == true)
        .if(viewModel.isProcessing == true) { view in
            view.overlay() {
                CustomProgressView()
            }
        }
        .onViewDidLoad() {
            viewModel.sync()
        }
        .onDisappear {
            viewModel.unsync()
        }
    }
}

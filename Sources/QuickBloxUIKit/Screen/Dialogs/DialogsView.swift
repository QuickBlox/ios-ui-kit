//
//  DialogsView.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 30.03.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxData
import QuickBloxDomain

public struct DialogsView: View {
    let settings = QuickBloxUIKit.settings.dialogsScreen
    let feature = QuickBloxUIKit.feature
    
    let connectStatus = QuickBloxUIKit.settings.dialogsScreen.connectStatus
    
    @StateObject private var viewModel: DialogsViewModel
    
    var onModifyContent: ((AnyView, Binding<Bool>) -> AnyView)?
    
    @available(*, deprecated, message: "Use init(factory: ViewModelFactory = Factory.viewModel) instead.")
    public init(dialogsList: DialogsViewModel,
                modifyContent: ((AnyView, Binding<Bool>) -> AnyView)? = nil,
                onBack: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: dialogsList)
        self.onModifyContent = modifyContent
        self.onBack = onBack
    }
    
    public init(factory: ViewModelFactory = Factory.viewModel) {
        let viewModel = factory.makeDialogsViewModel()
        _viewModel = StateObject(wrappedValue:viewModel)
    }
    
    private var onBack: (() -> Void)? = nil
    
    @State private var isDialogTypePresented: Bool = false {
        didSet {
            isNavigationBarPresented = !isDialogTypePresented
        }
    }
    @State private var isDeleteAlertPresented: Bool = false
    @State private var dialogForDeleting: QuickBloxData.Dialog? = nil
    
    @State private var searchText = ""
    @State private var submittedSearchTerm = ""
    
    @State var isNavigationBarPresented: Bool = true
    @State public var isPresentedItem: Bool = false
    
    private var items: [QuickBloxData.Dialog] {
        if settings.searchBar.isSearchable == false || submittedSearchTerm.isEmpty {
            return viewModel.dialogs
        } else {
            return viewModel.dialogs.filter { $0.name.lowercased()
                .contains(submittedSearchTerm.lowercased()) }
        }
    }
    
    @ViewBuilder
    private func container() -> some View {
        var defaultView: AnyView = AnyView(EmptyView())
        if isDialogTypePresented == true {
            defaultView = AnyView(DialogTypeView() { action in
                switch action {
                case .createDialog(let withType):
                    viewModel.navigator.moveToCreate(dialog: withType)
                case .cancel:
                    isDialogTypePresented = false
                }
            })
        } else {
            defaultView = AnyView(dialogsContentView().blur(radius: isDialogTypePresented ? settings.blurRadius : 0))
        }
        
        if let modify = onModifyContent {
            defaultView = modify(defaultView, $isNavigationBarPresented)
        }
        
        return  defaultView
            .onChange(of: viewModel.selectedItem, perform: { newSelectedItem in
                isDialogTypePresented = false
                isPresentedItem = newSelectedItem != nil
                
                guard let dialog = newSelectedItem as? QuickBloxData.Dialog else { return }
                viewModel.navigator.move(to: dialog)
                
            })
            .modifier(DialogListHeader(onDismiss: {
                viewModel.navigator.moveBack()
                onBack?()
            }, onTapDialogType: {
                isDialogTypePresented = true
            }))
            .navigationBarHidden(!isNavigationBarPresented)
    }
    
    @ViewBuilder
    private func dialogsContentView() -> some View {
        ZStack {
            settings.backgroundColor.ignoresSafeArea()
            switch viewModel.syncState {
            case .syncing(stage: let stage, error: _):
                VStack {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text(" " + connectStatus.connectionText(stage.rawValue) )
                            .foregroundColor(settings.dialogRow.lastMessage.foregroundColor)
                    }.padding(.top)
                    if items.isEmpty {
                        Spacer()
                    } else {
                        dialogsListView()
                    }
                }
            case .synced:
                dialogsListView()
            }
        }
        .deleteDialogAlert(isPresented: $isDeleteAlertPresented,
                           name: dialogForDeleting?.name ?? "",
                           onCancel: {
            dialogForDeleting = nil
        }, onTap: {
            viewModel.dialogToBeDeleted = dialogForDeleting
            if let dialogId = viewModel.dialogToBeDeleted?.id {
                viewModel.deleteDialog(withID: dialogId)
            }
            dialogForDeleting = nil
        })
        
        .if(viewModel.dialogToBeDeleted != nil) { view in
            view.overlay() {
                CustomProgressView()
            }
        }
    }
    
    @ViewBuilder
    private func dialogsListView() -> some View {
        if items.isEmpty,
           viewModel.syncState == .synced,
           viewModel.dialogToBeDeleted == nil {
            EmptyDialogsView()
        } else {
            List(items) { item in
                Button {
                    if (isIPad == true || isMac == true) && viewModel.selectedItem?.id == item.id {
                        return
                    }
                    viewModel.selectedItem = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        viewModel.selectedItem = item
                        isPresentedItem = true
                    }
                } label: {
                    DialogsRowBuilder.defaultRow(item)
                        .if(item.type != .public && viewModel.dialogToBeDeleted == nil, transform: { view in
                            view.swipeActions(edge: .trailing) {
                                Button(role: .destructive, action: {
                                    dialogForDeleting = item
                                    
                                    isDeleteAlertPresented = true
                                } ) {
                                    settings.dialogRow.leaveImage
                                }
                            }
                        })
                }
                .alignmentGuide(.listRowSeparatorLeading) { viewDimensions in
                    return items.last?.id == item.id ? viewDimensions[.leading]
                    : viewDimensions[.listRowSeparatorLeading]
                }
                .listRowBackground(settings.backgroundColor)
                .listRowInsets(EdgeInsets())
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .deleteDisabled(dialogForDeleting != nil)
        }
    }
    
    public var body: some View {
        container()
            .addSearchBar(
                isSearchable: settings.searchBar.isSearchable,
                searchText: $searchText,
                placeholder: settings.searchBar.searchTextField.placeholderText,
                submittedSearchTerm: $submittedSearchTerm
            )
            .onAppear {
                viewModel.startObserving()
            }
    }
}

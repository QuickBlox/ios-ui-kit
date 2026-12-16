//
//  PreviewUtils.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 21.03.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxDomain
import QuickBloxData
import Combine
import QuickBloxLog

public protocol QuickBloxUIKitViewModel: ObservableObject {
    var cancellables: Set<AnyCancellable> { get set}
    var tasks: Set<Task<Void, Never>> { get set}
    func sync()
    func unsync()
}

extension QuickBloxUIKitViewModel {
    public func sync() { }
    
    public func unsync() {
        prettyLog("Unsync Use Cases")
        
        tasks.forEach { if $0.isCancelled == false { $0.cancel() } }
        tasks.removeAll()
    }
}

//Identifies if XCode is running for previews
var previewAware: Bool {
    return ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
}

public enum Factory {
    static public var viewModel = ViewModelFactory()
}

open class ViewModelFactory {
    public init() { }
    
    open func makeDialogsViewModel() -> DialogsViewModel {
        return  DialogsViewModel(dialogsRepo: Repository.dialogs)
    }
    
    open func makeDialogViewModel(with dialogId: String,
                                  type: QuickBloxDomain.DialogType,
                                  name: String) -> DialogViewModel {
        return DialogViewModel(id: dialogId, type: type, name: name)
    }
    
    open func makeCreateDialogViewModel(with type: QuickBloxDomain.DialogType, name: String) -> CreateDialogViewModel {
        let dialog = Dialog(type: type, name: name)
        return CreateDialogViewModel(modeldDialog: dialog)
    }
    
    open func makeNewDialogViewModel() -> NewDialogViewModel {
        NewDialogViewModel()
    }
    
    open func makeDialogInfoViewModel(with dialog: QuickBloxData.Dialog) -> DialogInfoViewModel {
        DialogInfoViewModel(dialog)
    }
    
    open func makeAddMembersDialogViewModel(with dialog: QuickBloxData.Dialog) -> AddMembersDialogViewModel {
        AddMembersDialogViewModel(dialog)
    }
    
    open func makeRemoveMembersDialogViewModel(with dialog: QuickBloxData.Dialog) -> MembersDialogViewModel {
        MembersDialogViewModel(dialog: dialog)
    }
    
    open func makeForwardViewModel(with messages: [QuickBloxData.Message]) -> ForwardViewModel {
        ForwardViewModel(messages: messages)
    }
}

@available(*, deprecated, message: "The Fabric class is deprecated and will be removed in future versions.")
public class Fabric {
    public static var screen: ScreenFabric = ScreenFabric()
}

public var settings: ScreensProtocol = ScreenSettings(Theme())
public var feature: Feature = Feature()

class Sync {
    var state: AnyPublisher<SyncState, Never> {
        return subject.eraseToAnyPublisher()
    }
    
    private var subject: PassthroughSubject<SyncState, Never>
    = PassthroughSubject<SyncState, Never>()
    
    private let useCase: SyncData<DialogsRepository,
                                  UsersRepository,
                                  MessagesRepository,
                                  ConnectionRepository,
                                  Pagination>
    
    private var cancellables: Set<AnyCancellable> = Set<AnyCancellable>()
    
    init() {
        useCase = SyncData(dialogsRepo: Repository.dialogs,
                           usersRepo: Repository.users,
                           messagesRepo: Repository.messages,
                           connectRepo: Repository.connection)
        useCase.execute()
            .receive(on: RunLoop.main)
            .sink(receiveCompletion: { _ in },
                  receiveValue: { [weak self] state in
                self?.subject.send(state)
            })
            .store(in: &cancellables)
    }
}

public var syncState: AnyPublisher<SyncState, Never> {
    syncData()
    return sync!.state
}

var sync: Sync?

private func syncData() {
    if sync == nil {
        sync = Sync()
    }
}

@MainActor @ViewBuilder
@available(*, deprecated, message: "Use dialogsView(onExit:) instead, as onSelect is no longer needed.")
public func dialogsView(onExit: (() -> Void)? = nil,
                        onSelect: @escaping (_ tabIndex: TabIndex) -> Void) -> some View {
    DialogsView(dialogsList: DialogsViewModel(dialogsRepo: Repository.dialogs),
                onBack: {
        onExit?()
    })
    .onAppear {
        syncData()
    }
}

/// Displays a list of dialogs with an optional exit handler.
///
/// - Parameter onExit: A closure that is executed when the user exits the `DialogsView`.
/// - Returns: A SwiftUI `View` displaying the dialogs.
@MainActor @ViewBuilder
public func dialogsView(onExit: (() -> Void)? = nil) -> some View {
    DialogsView(dialogsList: DialogsViewModel(dialogsRepo: Repository.dialogs),
                onBack: {
        onExit?()
    })
    .onAppear {
        syncData()
    }
}

/// Displays a list of dialogs with optional content modification and exit handling.
///
/// - Parameters:
///   - onModifyContent: A closure that modifies the view's content, taking an `AnyView` and a `Binding<Bool>`.
///   - onExit: A closure that is executed when the user exits the `DialogsView`.
/// - Returns: A SwiftUI `View` displaying the dialogs with customizable content.
@MainActor @ViewBuilder
public func dialogsView(onModifyContent: ((AnyView, Binding<Bool>) -> AnyView)? = nil,
                        onExit: (() -> Void)? = nil) -> some View {
    DialogsView(dialogsList: DialogsViewModel(dialogsRepo: Repository.dialogs),
                modifyContent: onModifyContent,
                onBack: {
        onExit?()
    })
    .onAppear {
        syncData()
    }
}

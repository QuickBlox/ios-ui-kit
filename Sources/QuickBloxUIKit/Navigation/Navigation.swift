//
//  Navigation.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 23.09.2025.
//  Copyright © 2025 QuickBlox. All rights reserved.
//

import SwiftUI
import Combine
import QuickBloxDomain
import QuickBloxData

public extension Navigation {
    public static func moveBack() {
        Coordinator.router.pop()
    }
    
    public static func moveToRoot() {
        Coordinator.router.popToRoot()
    }
    
    public static func selectDetail(_ destination: Navigation.Destination) {
        Coordinator.router.selectDetail(destination)
    }
    
    public static func selectSheet(_ destination: Navigation.Destination) {
        Coordinator.router.selectSheet(destination)
    }
    
    public static func selectSheetDetail(_ destination: Navigation.Destination) {
        Coordinator.router.selectSheetDetail(destination)
    }
    
    public static func dismissSheet() {
        Coordinator.router.dismissSheet()
    }
}

public enum Navigation {
    public enum NavigationEvent: Equatable {
        case didDismiss(Destination)
        case didPresent(Destination)
        case didPush(Destination)
        case didPop
        
        public static func == (lhs: NavigationEvent, rhs: NavigationEvent) -> Bool {
            switch (lhs, rhs) {
            case (.didDismiss(let l), .didDismiss(let r)): return l.id == r.id
            case (.didPresent(let l), .didPresent(let r)): return l.id == r.id
            case (.didPush(let l), .didPush(let r)): return l.id == r.id
            case (.didPop, .didPop): return true
            default: return false
            }
        }
    }
    
    public enum Factory {
        public static var navigator: NavigatorFactory {
            Coordinator.navigatorFactory
        }
    }
    
    open class NavigatorFactory {
        open func dialogList() -> DialogListNavigator { .init() }
        open func newDialog() -> NewDialogNavigator { .init() }
        open func createDialog() -> CreateDialogNavigator { .init() }
        open func dialog() -> DialogNavigator { .init() }
        open func dialogInfo() -> DialogInfoNavigator { .init() }
        open func removeMembers() -> RemoveMembersNavigator { .init() }
        open func forward() -> ForwardNavigator { .init() }
        
        public init() {}
    }
    
    public protocol Route: Identifiable,
                           Equatable,
                           Hashable {
        associatedtype Destination: View
        
        var id: String { get }
        
        @ViewBuilder
        func build() -> Destination
    }
    
    public struct AnyRoute: Navigation.Route {
        private class AnyBox {
            init() {}
            var id: String { fatalError("Abstract property. Require override.") }
            func build() -> AnyView { fatalError("Abstract method. Require override.") }
            func isEqual(to other: AnyBox) -> Bool { fatalError("Abstract method. Require override.") }
            func hash(into hasher: inout Hasher) { fatalError("Abstract method. Require override.") }
        }
        
        private final class Box<R: Route>: AnyBox {
            private let route: R
            
            override var id: String { route.id }
            
            init(_ route: R) { self.route =  route }
            
            override func build() -> AnyView { AnyView(route.build()) }
            
            override func isEqual(to other: AnyBox) -> Bool {
                guard let other = other as? Box<R> else { return false }
                return self.route.id == other.route.id
            }
            
            override func hash(into hasher: inout Hasher) { route.hash(into: &hasher) }
        }
        
        public var id: String { box.id }
        
        private let box: AnyBox
        
        public init<R: Route>(_ route: R) {
            self.box = Box(route)
        }
        
        public func build() -> AnyView {
            AnyView(self.box.build())
        }
        
        public func hash(into hasher: inout Hasher) {
            self.box.hash(into: &hasher)
        }
        
        public static func == (lhs: AnyRoute, rhs: AnyRoute) -> Bool {
            lhs.box.isEqual(to: rhs.box)
        }
    }
    
    public enum Destination: Hashable, Identifiable {
        private struct Constant {
            static let dialogListId = "navigation.destination:dialog-list"
            static let emptyDialogId = "navigation.destination:empty-dialog"
            static let createDialogId = "navigation.destination:create-dialog"
            static let newDialogId = "navigation.destination:new-dialog"
            static let forwardMessagesId = "navigation.destination:forward-messages"
        }
        
        case dialogList
        case emptyDialog
        case createDialog(with: QuickBloxDomain.DialogType, name: String)
        case newDialog(with: QuickBloxDomain.DialogType)
        case groupDialog(with: String, name: String)
        case groupDialogInfo(with: QuickBloxData.Dialog)
        case groupDialogNonEditInfo(with: QuickBloxData.Dialog)
        case addingDialogMembers(for: QuickBloxData.Dialog)
        case removingDialogMembers(for: QuickBloxData.Dialog)
        case forwardMessages(messages: [QuickBloxData.Message])
        case privateDialog(with: String, name: String)
        case privateDialogInfo(with: QuickBloxData.Dialog)
        case custom(route: Navigation.AnyRoute)
        
        public var id: String {
            switch self {
            case .dialogList: return Constant.dialogListId
            case .emptyDialog: return Constant.emptyDialogId
            case .createDialog(let dialog): return Constant.createDialogId
            case .newDialog: return Constant.newDialogId
            case .groupDialog(let dialogId, let name): return dialogId
            case .groupDialogInfo(let dialog): return dialog.id
            case .groupDialogNonEditInfo(let dialog): return dialog.id
            case .addingDialogMembers(let dialog): return dialog.id
            case .removingDialogMembers(let dialog): return dialog.id
            case .forwardMessages: return Constant.forwardMessagesId
            case .privateDialog(let dialogId, let name): return dialogId
            case .privateDialogInfo(let dialog): return dialog.id
            case .custom(route: let route): return route.id
            }
        }
        
        @ViewBuilder
        public func build() -> some View {
            switch self {
            case .dialogList: DialogListRoute(id: Constant.dialogListId).build()
            case .emptyDialog: EmptyDialogRoute(id: Constant.emptyDialogId).build()
            case .createDialog(with: let type, let name): CreateDialogRoute(id: Constant.createDialogId,
                                                                            type: type,
                                                                            name: name).build()
            case .newDialog(with: let type): NewDialogRoute(id: Constant.newDialogId, type: type).build()
            case .groupDialog(let dialogId, let name): GroupDialogRoute(with: dialogId, name: name).build()
            case .groupDialogInfo(let dialog): GroupDialogInfoRoute(with: dialog).build()
            case .groupDialogNonEditInfo(let dialog): GroupDialogNonEditInfoRoute(with: dialog).build()
            case .addingDialogMembers(let dialog): AddMembersDialogRoute(with: dialog).build()
            case .removingDialogMembers(let dialog): RemoveMembersRoute(with: dialog).build()
            case .forwardMessages(let messages): ForwardRoute(with: messages).build()
            case .privateDialog(let dialogId, let name): PrivateDialogRoute(with: dialogId, name: name).build()
            case .privateDialogInfo(let dialog): PrivateDialogInfoRoute(with: dialog).build()
            case .custom(route: let route): route.build()
            }
        }
    }
    
    public enum Device {
        public static let isPhone = UIDevice.current.userInterfaceIdiom == .phone
    }
    
    open class Router {
        public class DestinationHolder: ObservableObject {
            @Published public var destination: Navigation.Destination?
            
            public init(_ destination: Navigation.Destination? = nil) {
                self.destination = destination
            }
        }
        
        public class SheetStackHolder: ObservableObject {
            @Published public var destination: Navigation.Destination?
            @Published public var path = [Destination]()
        }
        
        public class NavigationStackHolder: ObservableObject {
            public var root: DestinationHolder = .init(Device.isPhone ? .dialogList : .emptyDialog)
            @Published public var path = [Destination]()
        }
        
        public var navigation = NavigationStackHolder()
        
        open lazy var sidebar: DestinationHolder = {
            .init(.dialogList)
        }()
        
        public var sheet = SheetStackHolder()
        
        internal var onDismissAction: (() -> Void)?
        
        public let navigationEvents = PassthroughSubject<NavigationEvent, Never>()
        
        public init(onDismissAction: (() -> Void)? = nil) { }
        
        open func selectDetail(_ destination: Navigation.Destination) {
            if Device.isPhone {
                push(destination)
            } else {
                navigation.root.destination = destination
                navigationEvents.send(.didPresent(destination))
            }
        }
        
        open func push(_ destination: Navigation.Destination) {
            navigation.path.append(destination)
            navigationEvents.send(.didPush(destination))
        }
        
        func pop() {
            if navigation.path.isEmpty {
                onDismissAction?()
                navigationEvents.send(.didPop)
                return
            }
            let dismissed = navigation.path.removeLast()
            navigationEvents.send(.didDismiss(dismissed))
        }
        
        func popToRoot() {
            navigation.path.removeLast(navigation.path.count)
        }
        
        open func selectSheet(_ destination: Navigation.Destination) {
            if sheet.destination != nil || sheet.path.isEmpty == false {
                dismissSheet()
            }
            sheet.destination = destination
            navigationEvents.send(.didPresent(destination))
        }
        
        open func selectSheetDetail(_ destination: Navigation.Destination) {
            sheet.path.append(destination)
            navigationEvents.send(.didPush(destination))
        }
        
        open func dismissSheet() {
            if let dismissed = sheet.destination {
                navigationEvents.send(.didDismiss(dismissed))
            }
            sheet.destination = nil
            sheet.path.removeAll()
        }
    }
    
    public struct ModalPresenter: ViewModifier {
        @ObservedObject var sheet: Router.SheetStackHolder
        
        public func body(content: Content) -> some View {
            content
                .sheet(item: $sheet.destination) { route in
                    NavigationStack(path: $sheet.path) {
                        route.build()
                            .navigationDestination(for: Navigation.Destination.self) { route in
                                route.build()
                            }
                    }
                }
        }
    }
    
    private struct RootStackContent: View {
        @ObservedObject var navigation: Router.NavigationStackHolder
        
        var body: some View {
            NavigationStack(path: $navigation.path) {
                DestinationContent(holder: navigation.root)
                    .navigationDestination(for: Navigation.Destination.self) { route in
                        route.build()
                    }
            }
        }
    }
    
    private struct DestinationContent: View {
        @ObservedObject var holder: Router.DestinationHolder
        
        var body: some View {
            holder.destination?.build()
                .id(holder.destination?.id)
        }
    }
    
    public struct Root: View {
        @State private var columnVisibility: NavigationSplitViewVisibility = .all
        
        internal init() { }
        
        public func onDismiss(_ action: @escaping () -> Void) -> some View {
            self.onAppear {
                Coordinator.router.onDismissAction = action
            }
        }
        
        public var body: some View {
            Group {
                if Device.isPhone {
                    RootStackContent(navigation: Coordinator.router.navigation)
                } else {
                    NavigationSplitView(columnVisibility: $columnVisibility) {
                        DestinationContent(holder: Coordinator.router.sidebar)
                    } detail: {
                        RootStackContent(navigation: Coordinator.router.navigation)
                    }
                }
            }
            .modifier(ModalPresenter(sheet: Coordinator.router.sheet))
        }
    }
    
    public final class Coordinator {
        
        private static var shared: Navigation.Coordinator = .init()
        
        private var routerInstance: Navigation.Router = .init()
        
        private var routerCustomized = false
        
        private var navigatorFactoryInstance: Navigation.NavigatorFactory = .init()
        
        public static var navigatorFactory: Navigation.NavigatorFactory {
            shared.navigatorFactoryInstance
        }
        
        public static func setup(navigatorFactory: Navigation.NavigatorFactory) -> Navigation.Coordinator {
            shared.navigatorFactoryInstance = navigatorFactory
            return shared
        }
        
        public static var router: Navigation.Router {
            shared.routerInstance
        }
        
        public static func setup(router: Navigation.Router) -> Navigation.Coordinator {
            guard shared.routerCustomized == false else {
                return shared
            }
            shared.routerInstance = router
            shared.routerCustomized = true
            
            return shared
        }
        
        @ViewBuilder
        public static var rootView: Root {
            Navigation.Root()
        }
        
        fileprivate init() {}
    }
}

// MARK: - Navigation Events Publisher Extensions
extension Publisher where Output == Navigation.NavigationEvent, Failure == Never {
    /// Filters events for dismissal of specific destination types
    public func onDismiss(
        of destinationType: @escaping (Navigation.Destination) -> Bool
    ) -> AnyPublisher<Navigation.Destination, Never> {
        compactMap { event -> Navigation.Destination? in
            if case .didDismiss(let destination) = event,
               destinationType(destination) {
                return destination
            }
            return nil
        }
        .eraseToAnyPublisher()
    }
    
    /// Filters events for presentation of specific destination types
    public func onPresent(
        of destinationType: @escaping (Navigation.Destination) -> Bool
    ) -> AnyPublisher<Navigation.Destination, Never> {
        compactMap { event -> Navigation.Destination? in
            if case .didPresent(let destination) = event,
               destinationType(destination) {
                return destination
            }
            return nil
        }
        .eraseToAnyPublisher()
    }
    
    /// Convenience method for listening to ForwardView dismissal
    public func onForwardDismiss() -> AnyPublisher<Void, Never> {
        onDismiss { destination in
            if case .forwardMessages = destination { return true }
            return false
        }
        .map { _ in () }
        .eraseToAnyPublisher()
    }
}

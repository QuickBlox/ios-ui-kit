//
//  SyncDataTests.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 20.04.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import XCTest
import Combine

@testable import QuickBloxDomain
@testable import QuickBloxData
@testable import QuickBloxLog


extension LastMessage {
    static var `default` = LastMessage(id: SyncDataTests.Test.messageId,
                                       text: SyncDataTests.Test.lastMessageText,
                                       dateSent: SyncDataTests.Test.lastMessageDateSend,
                                       userId: SyncDataTests.Test.senderId)
}

extension Dialog {
    static let `default` =
    Dialog(id: "123423cvern",
           type: .private,
           participantsIds: [],
           photo: "",
           ownerId: "",
           createdAt: Date(),
           updatedAt: Date(),
           lastMessage: LastMessage.default,
           unreadMessagesCount: 0)
    
    static let withEmptyId = Dialog(id: "",
                                    type: .private,
                                    participantsIds: [],
                                    photo: "",
                                    ownerId: "",
                                    createdAt: Date(),
                                    updatedAt: Date(),
                                    unreadMessagesCount: 0)
    
    static let alice = Dialog(id: "1a2b3c4d5e",
                              type: .private ,
                              name: "Alice",
                              participantsIds: [],
                              photo: "",
                              ownerId: "",
                              createdAt: Date(),
                              updatedAt: Date(),
                              lastMessage: LastMessage.default,
                              unreadMessagesCount: 0)
    static let bob = Dialog(id: "2b3c4d5e6f",
                            type: .private ,
                            name: "Bob",
                            participantsIds: [],
                            photo: "",
                            ownerId: "",
                            createdAt: Date(),
                            updatedAt: Date(),
                            lastMessage: LastMessage.default,
                            unreadMessagesCount: 0)
    static let new = Dialog(id: "3c4d5e6f7g",
                            type: .private ,
                            name: "new",
                            participantsIds: [],
                            photo: "",
                            ownerId: "",
                            createdAt: Date(),
                            updatedAt: Date(),
                            lastMessage: LastMessage.default,
                            unreadMessagesCount: 0)
}

extension Message {
    static let bobMessage = Message (
        id: SyncDataTests.Test.messageId,
        dialogId: Dialog.bob.id,
        text: SyncDataTests.Test.lastMessageText,
        userId: SyncDataTests.Test.senderId,
        date: SyncDataTests.Test.date,
        isOwnedByCurrentUser: true
    )
    
    static let bobNewMessage = Message (
        id: SyncDataTests.Test.newMessageId,
        dialogId: Dialog.bob.id,
        text: SyncDataTests.Test.lastMessageText,
        userId: SyncDataTests.Test.senderId,
        date: SyncDataTests.Test.date,
        isOwnedByCurrentUser: true
    )
}

final class SyncDataTests: XCTestCase {
    
    struct Test {
        static let maxDialogsCount = 4
        
        // id
        static let stringId = "1a2b3c4d5e"
        static let dialogId = "2b3c4d5e6f"
        static let messageId = "3a4b5c6d7e"
        static let newMessageId = "4b5c6d7e8d"
        static let senderId = "b2c3d4e5f6"
        // ids
        static let singleStringIds  = ["a1b2c3d4e5"]
        static let emptyStringIds   = [String]()
        static let stringIds        = ["2a3b4c5d6e", "3a4b5c6d7e", "4a5b6c7d8e"]
        static let stringableIntIds = ["1234567", "2345678", "3456789"]
        static let mixStringIds     = [""] + stringableIntIds + stringIds
        
        /// equel to stringableIntIds
        static let intIds = [1234567,
                             2345678,
                             3456789]
        
        static let updatedIntIds = [456789,
                                    567891,
                                    678912]
        
        
        static let name = "TestName"
        static let updatedName = "NameToUpdate"
        static let lastMessageText = "Last Message Text"
        static let lastMessageDateSend = Date()
        static let intId = 1234567
        
        static let date = Date()
    }
    
    private var cancellables: Set<AnyCancellable>!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDownWithError() throws {
        cancellables = nil
        try super.tearDownWithError()
    }
}

extension SyncDataTests {
    func testSyncDialogs() async throws {
        let session = QBSessionWrapper()
        try await session.start()
        
        let remoteSource = RemoteDataSource()
        let localSource = LocalDataSource()
        
        let dialogsRepo = DialogsRepository(remote: remoteSource,
                                            local: localSource)
        
        let usersRepo = UsersRepository(remote: remoteSource,
                                        local: localSource)
        
        let messagesRepo = MessagesRepository(remote: remoteSource,
                                             local: localSource)
        
        let connectRepo = ConnectionRepository(remote: remoteSource)
        
        let observeUseCase = DialogsUpdates(repo: dialogsRepo)
        
        await observeUseCase.execute()
            .sink { dialogs in
                prettyLog(label: "Observe dialogs", dialogs.count)
            }
            .store(in: &cancellables)
        
        try await Task.sleep(.halfSecond)
        
        let syncUseCase = SyncData(dialogsRepo: dialogsRepo,
                                   usersRepo: usersRepo,
                                   messagesRepo: messagesRepo,
                                   connectRepo: connectRepo)
        
        let syncExp = expectation(description: "sync dialogs")
        syncUseCase.execute()
            .sink { state in
                switch state {
                case .syncing(stage: let stage): print(stage)
                case .synced: syncExp.fulfill()
                }
            }
            .store(in: &cancellables)
        
        await fulfillment(of: [syncExp], timeout: 60.0)
        
        let syncDialogUseCase = SyncDialog(dialogId: "643931bc32eaaf003bf1be88",
                                           dialogsRepo: dialogsRepo,
                                           usersRepo: usersRepo,
                                           messageRepo: messagesRepo)
        syncDialogUseCase.execute()
            .sink { dialog in
                prettyLog(label: "Sync dialog", dialog)
            }
            .store(in: &cancellables)
                
        let dialogs = try await dialogsRepo.getAllDialogsFromLocal()
        XCTAssertFalse(dialogs.isEmpty)
        for dialog in dialogs {
            XCTAssertFalse(dialog.participantsIds.isEmpty)
            if dialog.type == .private {
                XCTAssertTrue(dialog.participantsIds.count == 2)
            }
            
            let dialogId = "645eaa0632eaaf0032cf8846"
            let messageId = "645eaca73fd89d5f5c000020"
            if dialog.id == dialogId {
                let getMessage =
                GetMessage(id: messageId,
                           dialogId: dialogId,
                           repo: MessagesRepository(remote: remoteSource,
                                                    local: localSource))
                do {
                    let message = try await getMessage.execute()
                    prettyLog(message)
                } catch {
                    prettyLog(error)
                }
            }
        }
        
        try await Task.sleep(.halfSecond)
        try await session.stop()
    }
    
    func testUpdateDiaog() async throws {
        let remoteSource = RemoteDataSource()
        let localSource = LocalDataSource()
        
        let dialogsRepo = DialogsRepository(remote: remoteSource,
                                            local: localSource)
        let usersRepo = UsersRepository(remote: remoteSource,
                                        local: localSource)
        let messagesRepo = MessagesRepository(remote: remoteSource,
                                        local: localSource)
        let connectRepo = ConnectionRepository(remote: remoteSource)
        
        let syncUseCase = SyncData(dialogsRepo: dialogsRepo,
                                   usersRepo: usersRepo,
                                   messagesRepo: messagesRepo,
                                   connectRepo: connectRepo)
        
        try await dialogsRepo.save(dialogToLocal: Dialog.alice)
        var dialogs = try await dialogsRepo.getAllDialogsFromLocal()
        XCTAssertTrue(dialogs.count == 1)
        
        try await dialogsRepo.save(dialogToLocal: Dialog.bob)
        dialogs = try await dialogsRepo.getAllDialogsFromLocal()
        XCTAssertTrue(dialogs.count == 2)
        var dialog = try await dialogsRepo.get(dialogFromLocal: Dialog.bob.id)
        XCTAssertTrue(dialog.messages.isEmpty)
        
        try await syncUseCase.update(dialog: Message.bobMessage)
        dialog = try await dialogsRepo.get(dialogFromLocal: Dialog.bob.id)
        XCTAssertTrue(dialog.messages.count == 1)
        
        try await syncUseCase.update(dialog: Message.bobMessage)
        dialog = try await dialogsRepo.get(dialogFromLocal: Dialog.bob.id)
        XCTAssertTrue(dialog.messages.count == 1)
        
        try await syncUseCase.update(dialog: Message.bobNewMessage)
        dialog = try await dialogsRepo.get(dialogFromLocal: Dialog.bob.id)
        XCTAssertTrue(dialog.messages.count == 2)
    }
}

//
//  SyncDialogTests.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 24.04.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import XCTest
import Combine
import QuickBloxLog
@testable import QuickBloxDomain
@testable import QuickBloxData

final class SyncDialogTests: XCTestCase {

    var dialogsRepo: DialogsRepository!
    var usersRepo: UsersRepository!
    var messagesRepo: MessagesRepository!

    private var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        try super.setUpWithError()
        cancellables = Set<AnyCancellable>()
        let remote = RemoteDataSource()
        let local = LocalDataSource()
        dialogsRepo = DialogsRepository(remote: remote, local: local)
        usersRepo = UsersRepository(remote: remote, local: local)
        messagesRepo = MessagesRepository(remote: remote, local: local)
    }

    override func tearDownWithError() throws {
        cancellables = nil
        dialogsRepo = nil
        usersRepo = nil

        try super.tearDownWithError()
    }

    func testExecuteGroupDialog() async throws {
        let session = QBSessionWrapper()
        try await session.start()

        let useCase  = SyncDialog(dialogId: "645e659107a49d003900bbae",
                                  dialogsRepo: dialogsRepo,
                                  usersRepo: usersRepo,
                                  messageRepo: messagesRepo)

        let syncDialogExp = expectation(description: "sync dialog")
        useCase.execute().sink(receiveValue: { result in
            prettyLog(result)
            XCTAssertTrue(result.type == .group)
            XCTAssertFalse(result.participantsIds.isEmpty)
            syncDialogExp.fulfill()
        }).store(in: &cancellables)

        await fulfillment(of: [syncDialogExp], timeout: 5.0)
        
        try await session.stop()
    }
    
    func testExecutePrivateDialog() async throws {
        let session = QBSessionWrapper()
        try await session.start()

        let useCase  = SyncDialog(dialogId: "645e7efc32eaaf0032cf87f9",
                                  dialogsRepo: dialogsRepo,
                                  usersRepo: usersRepo,
                                  messageRepo: messagesRepo)

        let syncDialogExp = expectation(description: "sync dialog")
        useCase.execute().sink(receiveValue: { result in
            prettyLog(result)
            XCTAssertTrue(result.type == .private)
            XCTAssertFalse(result.participantsIds.isEmpty)
            syncDialogExp.fulfill()
        }).store(in: &cancellables)

        await fulfillment(of: [syncDialogExp], timeout: 5.0)
        
        try await session.stop()
    }
}

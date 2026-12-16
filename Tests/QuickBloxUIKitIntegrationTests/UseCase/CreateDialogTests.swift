//
//  CreateDialogTests.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 16.10.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import XCTest
import Combine
@testable import Quickblox
@testable import QuickBloxData
@testable import QuickBloxDomain

final class CreateDialogTests: XCTestCase {
    
    var dialogsRepo: DialogsRepository!
    
    var remote: RemoteDataSource!
    var local: LocalDataSource!
    
    private var cancellables: Set<AnyCancellable>!
    
    var newDialog: Dialog?

    override func setUpWithError() throws {
        try super.setUpWithError()
        
        cancellables = Set<AnyCancellable>()
        
        remote = RemoteDataSource()
        local = LocalDataSource()
        
        dialogsRepo = DialogsRepository(remote: remote, local: local)
    }

    override func tearDownWithError() throws {
        dialogsRepo = nil
        remote = nil
        local = nil
        
        cancellables = nil
        
        newDialog = nil

        try super.tearDownWithError()
    }

    func testCreateAndDeleteGroupDialog() async throws {
        let session = QBSessionWrapper()
        try await session.start()
        
        try await remote.checkConnection()
        
        let observe = CreateDialogObserver(repo: dialogsRepo)
        
        let syncDialogExp = expectation(description: "sync dialog")
        observe.execute()
            .receive(on: RunLoop.main)
            .sink { [weak self]  dialog in
                self?.newDialog = dialog
                syncDialogExp.fulfill()
            }
            .store(in: &cancellables)
        
        var dialog = Dialog(type: .group)
        dialog.name = "Create Dialog UI Kit Unit Test"
        dialog.participantsIds = [
            "90330940",
            "130109171",
        ]
        
        let createUseCase = CreateDialog(dialog: dialog,
                                         repo: dialogsRepo)
        try await createUseCase.execute()
        
        await fulfillment(of: [syncDialogExp], timeout: 5.0)
        
        try await Task.sleep(.halfSecond)
        
        guard let newDialog = newDialog else {
            XCTFail()
            return
        }
        
        let removeUseCase = LeaveDialog(dialog: newDialog,
                                        repo: dialogsRepo)
        try await removeUseCase.execute()
        
        try await Task.sleep(.halfSecond)
        
        try await session.stop()
    }
}

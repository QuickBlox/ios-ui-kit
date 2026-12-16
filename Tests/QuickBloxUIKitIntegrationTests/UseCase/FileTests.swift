//
//  UploadFile.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 24.04.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import XCTest
import Foundation
import QuickBloxLog

@testable import QuickBloxDomain
@testable import QuickBloxData

final class FileTests: XCTestCase {
    var repo: FilesRepository!
    var local: LocalFilesDataSource!
    
    var imageData: Data!
    
    override func setUp() async throws {
        try await super.setUp()
        
        guard let url = Bundle.module.url(forResource: "testImage",
                                          withExtension: "png") else {
            XCTFail()
            return
        }
        imageData = try Data(contentsOf: url)
        local = LocalFilesDataSource()
        repo = FilesRepository(remote: RemoteDataSource(),
                               local: local)
    }
    
    override func tearDownWithError() throws {
        local = nil
        repo = nil
        imageData = nil
        
        try super.tearDownWithError()
    }
}

extension FileTests {
    func testExecute() async throws {
        let session = QBSessionWrapper()
        try await session.start()
        
        guard let url = Bundle.module.url(forResource: "testImage",
                                          withExtension: "png") else {
            XCTFail()
            return
        }
        let imageData = try Data(contentsOf: url)
        
        do {
            let uploadCase = UploadFile(data: imageData,
                                        ext: .png,
                                        name: "test_ios.png",
                                        isPublic: false,
                                        repo: repo)
            let uploaded = try await uploadCase.execute()
            XCTAssertEqual(uploaded.data, imageData)
            XCTAssertEqual(uploaded.info.name, "test_ios.png")
            XCTAssertFalse(uploaded.info.path.remote.isEmpty)
            XCTAssertFalse(uploaded.info.path.local.isEmpty)
            prettyLog(label:"uploaded", uploaded)
            
            let getCaseWithIdLocal = GetFile(id: uploaded.id, repo: repo)
            let receivedByIdLocal = try await getCaseWithIdLocal.execute()
            XCTAssertEqual(receivedByIdLocal.data, imageData)
            XCTAssertFalse(uploaded.info.path.remote.isEmpty)
            XCTAssertFalse(uploaded.info.path.local.isEmpty)
            prettyLog(label:"receivedByIdLocal", receivedByIdLocal)
            
            try await local.deleteFile(LocalFileDTO(id: uploaded.id))
            
            let getCaseWithIdRemote = GetFile(id: uploaded.id, repo: repo)
            let receivedByIdRemote = try await getCaseWithIdRemote.execute()
            XCTAssertEqual(receivedByIdRemote.data, imageData)
            XCTAssertFalse(uploaded.info.path.remote.isEmpty)
            XCTAssertFalse(uploaded.info.path.local.isEmpty)
            prettyLog(label:"receivedByIdRemote",receivedByIdRemote)
            
            try await local.deleteFile(LocalFileDTO(id: receivedByIdRemote.id))
            
            let getCaseWithPath = GetFile(id: uploaded.info.path.remote, repo: repo)
            let receivedByPath = try await getCaseWithPath.execute()
            XCTAssertFalse(uploaded.info.path.remote.isEmpty)
            XCTAssertFalse(uploaded.info.path.local.isEmpty)
            prettyLog(label:"receivedByPath", receivedByPath)
            
            try await local.deleteFile(LocalFileDTO(id: receivedByPath.id))
            
            if let url = URL(string: uploaded.info.path.remote),
               let uuid = url.pathComponents.last {
                let getCaseWithUUID = GetFile(id: uuid.components(separatedBy: ".")[0], repo: repo)
                let receivedByUUID = try await getCaseWithUUID.execute()
                XCTAssertEqual(receivedByUUID.data, imageData)
                XCTAssertFalse(uploaded.info.path.remote.isEmpty)
                XCTAssertFalse(uploaded.info.path.local.isEmpty)
                prettyLog(label:"receivedByUUID", receivedByUUID)
                try await local.deleteFile(LocalFileDTO(id: receivedByUUID.id))
            }
            
            let dto = LocalFileDTO(id: uploaded.info.path.remote,
                                   type: uploaded.info.type,
                                   data: uploaded.data,
                                   path: uploaded.info.path)
            let savedDTO = try await local.createFile(dto)
            prettyLog(label:"savedDTO", savedDTO.id)
            let getedDTO = try await local.getFile(dto)
            prettyLog(label:"getedDTO", getedDTO.id)
            try await local.deleteFile(dto)
            await XCTAssertThrowsException(
                try await local.getFile(dto)
                , equelTo: DataSourceException.notFound())
            
            let removeCase = RemoveFile(id: uploaded.id, repo: repo)
            try await XCTAssertNoThrowsException(
                try await removeCase.execute()
            )
            
        } catch {
            prettyLog(error)
            XCTFail()
        }
        

    }
}

//
//  QBSessionWrapper.swift
//  QuickBloxUIKit
//
//  Created by Injoit on 14.02.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import Foundation
import Quickblox

struct CredentialsConstant {
    let applicationID: UInt = 75949
    let authKey             = "DdS7zxMEm5Q7DaS"
    let authSecret          = "g88RhdOjnDOqFkv"
    let accountKey          = "uK_8uinNyz8-npTNB6tx"
    let apiEndpoint         = "https://api.quickblox.com"
    
    let login               = "UIKitiOS14Pro"
    let password            = "quickblox"
}

class QBSessionWrapper: NSObject, QBSessionManagerDelegate {
    private lazy var manager: QBSessionManager = {
        QBSessionManager.instance
    }()
    
    private enum WrapperError: LocalizedError {
        case unexpected
    }
    
    private let creds = CredentialsConstant()
    
    override init() {
        super.init()

        QBSettings.applicationID = creds.applicationID
        QBSettings.accountKey = creds.accountKey
        
        manager.addDelegate(self)
    }
    
    typealias SessionResult = (Result<QBASession, Error>) -> Void
    private var result: SessionResult? = nil
    
    func start() async throws {
        let server =
        QBAuthServerImitation(appId: creds.applicationID,
                              authKey: creds.authKey,
                              authSecret: creds.authSecret,
                              accountKey: creds.accountKey,
                              apiEndpoint: creds.apiEndpoint)
        let user = (creds.login, creds.password)
        let token = try await server.createToken(user)
        
        _ = try await start(with: token)
        //For test when session connected
//        let session = try await start(with: token)
//        try await connect(with: session)
    }
    
    private func start(with token: String) async throws -> QBASession {
        return try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<QBASession, Error>) in
            start(with: token) { result in
                switch result {
                case .success(let session):
                    continuation.resume(returning: session)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func connect(with session: QBASession) async throws {
        guard let token = session.token, session.userID != 0 else {
            throw WrapperError.unexpected
        }
        
        if QBChat.instance.isConnected || QBChat.instance.isConnecting {
            return
        }
        
        try await QBChat.instance.connect(withUserID: session.userID, password: token)
    }
    
    private func disconnect() async throws {
        if QBChat.instance.isConnected || QBChat.instance.isConnecting {
            try await QBChat.instance.disconnect()
        }
    }
    
    func stop() async throws {
        try? await disconnect()
        return try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in
            QBRequest.destroySession { _ in
                continuation.resume()
            } .errorBlock { error in
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func start(with token: String,
                       result: @escaping SessionResult) {
        self.result = result
        manager.startSession(withToken: token)
    }
    
    //MARK: QBSessionManagerDelegate
    func sessionManager(_ manager: QBSessionManager,
                        didStartSessionWithDetails details: QBASession) {
        guard let result = self.result else { return }
        result(.success(details))
        self.result = nil
    }
    
    func sessionManager(_ manager: QBSessionManager,
                        didNotStartSessionWithError error: Error?) {
        guard let result = self.result else { return }
        
        result(.failure(error ?? WrapperError.unexpected))
        self.result = nil
    }
    
    func sessionManagerDidExpireSession(_ manager: QBSessionManager) {
        
    }
}

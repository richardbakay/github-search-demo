//
//  MockURLProtocol.swift
//  GitHubNetworking
//
//  Created by Richard Bakay on 2025.12.09.
//

import Foundation

final class MockURLProtocol: URLProtocol {
    struct StateSnapshot {
        let statusCode: Int
        let data: Data
    }

    final class MockState: @unchecked Sendable {
        private var responseData: Data = Data()
        private var statusCode: Int = 200

        private let lock = NSLock()

        func setStatusCode(_ code: Int) {
            lock.lock()
            statusCode = code
            lock.unlock()
        }

        func setResponseData(_ data: Data) {
            lock.lock()
            responseData = data
            lock.unlock()
        }

        func snapshot() -> StateSnapshot {
            lock.lock()
            let snap = StateSnapshot(statusCode: statusCode, data: responseData)
            lock.unlock()
            return snap
        }
    }

    // Safe due to @unchecked Sendable + NSLock protection.
    nonisolated static let state = MockState()

    // MARK: - URLProtocol
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canInit(with task: URLSessionTask) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }


    override func startLoading() {
        let url = request.url
        guard let url else { return }
        let snapshot = Self.state.snapshot()

        let response = HTTPURLResponse(
            url: url,
            statusCode: snapshot.statusCode,
            httpVersion: nil,
            headerFields: nil
        )!

        guard let client = client else { return }

        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: snapshot.data)
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

extension URLSession {
    static var mockSession: URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}

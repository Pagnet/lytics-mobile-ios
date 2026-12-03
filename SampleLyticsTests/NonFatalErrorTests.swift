//
//  NonFatalErrorTests.swift
//  Lytics
//
//  Created by Victor C Tavernari on 13/05/20.
//  Copyright © 2020 Taverna Apps. All rights reserved.
//

import XCTest
import Lytics
@testable import SampleLytics

class NonFatalErrorTests: XCTestCase {

    override func setUpWithError() throws {
        Lytics.unregisterAllProviders()
    }

    override func tearDownWithError() throws {
        XCTAssertGreaterThan(Lytics.providers.count, 0)
        Lytics.unregisterAllProviders()
        Lytics.shouldDispatchError = nil
    }

    func testSendCustomNonError(){
        let mock = ProviderMock()
        mock.errorValidation = { (error: Error, userInfo: [String: Any?]?) in
            XCTAssertEqual(TestError.withoutUserInfo.localizedDescription, (error as! TestError).localizedDescription)
            XCTAssertNil(userInfo)

        }
        try? Lytics.register(provider: mock)
        TestError.withoutUserInfo.dispatch()
    }

    func testSendCustomNonErrorWithUserInfo(){
        let mock = ProviderMock()
        let userInfoValue: [String: Any?] = ["test":"value"]
        mock.errorValidation = { (error: Error, userInfo: [String: Any?]?) in
            XCTAssertEqual(TestError.withUserInfo(data: userInfo!).localizedDescription, (error as! TestError).localizedDescription)
            XCTAssertNotNil(userInfo)
            XCTAssertEqual(userInfo!["test"] as! String, userInfoValue["test"] as! String)

        }
        try? Lytics.register(provider: mock)
        TestError.withUserInfo(data: userInfoValue).dispatch()
    }

    func testSendSystemError() {
        let mock = ProviderMock()
        mock.errorValidation = { (error: Error, userInfo: [String: Any?]?) in
            XCTAssertEqual(URLError(.dataNotAllowed), (error as! URLError))
            XCTAssertNil(userInfo)

        }
        try? Lytics.register(provider: mock)
        URLError(.dataNotAllowed).ly.dispatch()
    }

    func testSendSystemErrorWithAddtionarUserInfo() {
        let mock = ProviderMock()
        let userInfoValue: [String: Any?] = ["test2":"value2"]
        mock.errorValidation = { (error: Error, userInfo: [String: Any?]?) in
            XCTAssertEqual(URLError(.badURL), (error as! URLError))
            XCTAssertNil(userInfo!["test"] ?? nil)
            XCTAssertEqual(userInfo!["test2"] as! String, userInfoValue["test2"] as! String)

        }
        try? Lytics.register(provider: mock)
        URLError(.badURL).ly.dispatch(addtionalUserInfo: userInfoValue)
    }

    func testErrorFilteredOutIsNotDispatchedToAnyProvider() {
        let first = ProviderMock(name: "First")
        let second = ProviderMock(name: "Second")
        var dispatched = 0
        first.errorValidation = { _, _ in dispatched += 1 }
        second.errorValidation = { _, _ in dispatched += 1 }
        try? Lytics.register(provider: first)
        try? Lytics.register(provider: second)
        Lytics.shouldDispatchError = { error, _ in (error as? URLError)?.code != .userAuthenticationRequired }

        URLError(.userAuthenticationRequired).ly.dispatch()

        XCTAssertEqual(dispatched, 0)
    }

    func testErrorAllowedByFilterIsDispatchedWithItsUserInfo() {
        let mock = ProviderMock()
        let userInfoValue: [String: Any?] = ["test": "value"]
        var received: [String: Any?]?
        var filterUserInfo: [String: Any?]?
        mock.errorValidation = { _, userInfo in received = userInfo }
        try? Lytics.register(provider: mock)
        Lytics.shouldDispatchError = { error, userInfo in
            filterUserInfo = userInfo
            return (error as? URLError)?.code != .userAuthenticationRequired
        }

        URLError(.badURL).ly.dispatch(addtionalUserInfo: userInfoValue)

        XCTAssertEqual(received?["test"] as? String, "value")
        XCTAssertEqual(filterUserInfo?["test"] as? String, "value")
    }
}

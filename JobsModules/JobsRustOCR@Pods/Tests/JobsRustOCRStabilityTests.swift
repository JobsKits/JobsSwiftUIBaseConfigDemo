//
//  JobsRustOCRStabilityTests.swift
//  JobsRustOCR
//  Created by Jobs on 2026年12月4日，星期五.
//

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif
import XCTest
import Foundation
import JobsRustOCR  // 文字识别桥接

final class JobsRustOCRStabilityTests: XCTestCase {
    func testLinkedCoreReportsVersion() {
        let version = JobsRustOCR.coreVersion()
        XCTAssertNotNil(version.range(of: #"^jobs-rust-ocr/\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    @MainActor
    func testBundledSampleDecodesAsAnUprightImage() throws {
        let sample = try XCTUnwrap(JobsRustOCR.sampleImage())
        #if canImport(UIKit)
        XCTAssertEqual(sample.imageOrientation, .up)
        #endif
        XCTAssertGreaterThan(sample.size.width, 0)
        XCTAssertGreaterThan(sample.size.height, 0)
        XCTAssertLessThanOrEqual(max(sample.size.width, sample.size.height), 2_400)
    }

    func testCorruptInputReturnsPublicErrorOnMainThread() async {
        let input = Data([0xff,
                          0x00,
                          0x01])
        XCTAssertNil(JobsRustOCR.image(from: input))

        let completed = expectation(description: "损坏图片在主线程返回解码错误")
        JobsRustOCR.recognize(data: input) { result, error in
            XCTAssertTrue(Thread.isMainThread)
            XCTAssertNil(result)
            let failure = error as NSError?
            XCTAssertEqual(failure?.domain, JobsRustOCRErrorDomain)
            XCTAssertEqual(failure?.code, 2)
            completed.fulfill()
        }
        let status = await XCTWaiter.fulfillment(of: [completed], timeout: 5)
        XCTAssertEqual(status, .completed)
    }
}

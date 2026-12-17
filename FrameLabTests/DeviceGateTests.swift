import XCTest
@testable import FrameLabCore

final class DeviceGateTests: XCTestCase {
    func testParsesValidIPhoneIdentifiers() {
        XCTAssertEqual(DeviceGate.parseMachineIdentifier("iPhone15,4"), .init(major: 15, minor: 4))
        XCTAssertEqual(DeviceGate.parseMachineIdentifier("iPhone16,1"), .init(major: 16, minor: 1))
        XCTAssertEqual(DeviceGate.parseMachineIdentifier("iPhone17,2"), .init(major: 17, minor: 2))
        XCTAssertEqual(DeviceGate.parseMachineIdentifier(" iPhone15,5\n"), .init(major: 15, minor: 5))
    }

    func testRejectsMalformedAndNonIPhoneIdentifiers() {
        XCTAssertNil(DeviceGate.parseMachineIdentifier(""))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPad16,3"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPod9,1"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("arm64"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPhone15"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPhone15,4,1"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPhone15,a"))
        XCTAssertNil(DeviceGate.parseMachineIdentifier("iPhone-15,4"))
    }

    func testNumericVersionThresholdCutoffAt15Comma4() {
        // Unsupported (< 15,4)
        XCTAssertFalse(DeviceGate.isSupported(identifier: "iPhone14,7"))
        XCTAssertFalse(DeviceGate.isSupported(identifier: "iPhone15,2"))
        XCTAssertFalse(DeviceGate.isSupported(identifier: "iPhone15,3"))
        XCTAssertFalse(DeviceGate.isSupported(identifier: "iPhone9,10"))

        // Supported (>= 15,4)
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone15,4"))
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone15,5"))
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone15,10")) // numeric 10 > 4
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone16,1"))
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone17,5"))
        XCTAssertTrue(DeviceGate.isSupported(identifier: "iPhone100,0")) // numeric 100 > 15
    }
}

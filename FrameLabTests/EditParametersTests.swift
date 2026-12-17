import XCTest
@testable import FrameLabCore

final class EditParametersTests: XCTestCase {
    func testDefaultsAreZero() {
        let params = EditParameters()
        XCTAssertEqual(params.exposure, 0)
        XCTAssertEqual(params.highlights, 0)
        XCTAssertEqual(params.shadows, 0)
        XCTAssertEqual(params.contrast, 0)
        XCTAssertEqual(params.warmth, 0)
        XCTAssertEqual(params.vibrance, 0)
        XCTAssertEqual(params.fade, 0)
        XCTAssertEqual(params.glow, 0)
        XCTAssertEqual(params.grain, 0)
    }

    func testInitializerClampsSignedAndEffectRanges() {
        let params = EditParameters(
            exposure: 250,
            highlights: -250,
            shadows: 100,
            contrast: -100,
            warmth: .infinity,
            vibrance: .nan,
            fade: -15,
            glow: 150,
            grain: .nan
        )

        XCTAssertEqual(params.exposure, 100)
        XCTAssertEqual(params.highlights, -100)
        XCTAssertEqual(params.shadows, 100)
        XCTAssertEqual(params.contrast, -100)
        XCTAssertEqual(params.warmth, 100)
        XCTAssertEqual(params.vibrance, 0)
        XCTAssertEqual(params.fade, 0)
        XCTAssertEqual(params.glow, 100)
        XCTAssertEqual(params.grain, 0)
    }

    func testPropertyMutationClampsInPlace() {
        var params = EditParameters()
        params.exposure = -180
        params.contrast = 120
        params.fade = -5
        params.glow = 105
        params.grain = 42.5

        XCTAssertEqual(params.exposure, -100)
        XCTAssertEqual(params.contrast, 100)
        XCTAssertEqual(params.fade, 0)
        XCTAssertEqual(params.glow, 100)
        XCTAssertEqual(params.grain, 42.5)
    }

    func testCodableDecodingClampsOutOfRangePayloads() throws {
        let json = """
        {"exposure":999,"highlights":-999,"shadows":12,"contrast":-12,"warmth":50,"vibrance":-50,"fade":-10,"glow":200,"grain":33}
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode(EditParameters.self, from: data)

        XCTAssertEqual(decoded.exposure, 100)
        XCTAssertEqual(decoded.highlights, -100)
        XCTAssertEqual(decoded.fade, 0)
        XCTAssertEqual(decoded.glow, 100)
        XCTAssertEqual(decoded.grain, 33)
    }
}

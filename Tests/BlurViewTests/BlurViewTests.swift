import XCTest
@testable import BlurView

final class BlurViewTests: XCTestCase {

    func testBlurViewCoreExists() {
        // Verify the module can be imported
        XCTAssertTrue(true, "BlurView module imported successfully")
    }

    func testGradientStopClamping() {
        let stop = BlurGradientStop(location: -0.1, intensity: 1.2).clamped
        XCTAssertEqual(stop.location, 0)
        XCTAssertEqual(stop.intensity, 1)
    }

    func testGradientTypeEqualityWithStops() {
        let stopsA = [
            BlurGradientStop(location: 0, intensity: 1),
            BlurGradientStop(location: 1, intensity: 0)
        ]
        let stopsB = [
            BlurGradientStop(location: 0, intensity: 1),
            BlurGradientStop(location: 0.5, intensity: 0.5),
            BlurGradientStop(location: 1, intensity: 0)
        ]

        let linear1 = BlurGradientType.linear(
            startPoint: CGPoint(x: 0, y: 0),
            endPoint: CGPoint(x: 1, y: 1),
            stops: stopsA
        )
        let linear2 = BlurGradientType.linear(
            startPoint: CGPoint(x: 0, y: 0),
            endPoint: CGPoint(x: 1, y: 1),
            stops: stopsA
        )
        let linear3 = BlurGradientType.linear(
            startPoint: CGPoint(x: 0, y: 1),
            endPoint: CGPoint(x: 1, y: 0),
            stops: stopsB
        )

        XCTAssertEqual(linear1, linear2)
        XCTAssertNotEqual(linear1, linear3)

        let radial1 = BlurGradientType.radial(
            center: CGPoint(x: 0.5, y: 0.5),
            startRadius: 0,
            endRadius: 1,
            stops: stopsA
        )
        let radial2 = BlurGradientType.radial(
            center: CGPoint(x: 0.5, y: 0.5),
            startRadius: 0,
            endRadius: 1,
            stops: stopsA
        )
        let radial3 = BlurGradientType.radial(
            center: CGPoint(x: 0.4, y: 0.4),
            startRadius: 0.1,
            endRadius: 0.9,
            stops: stopsB
        )

        XCTAssertEqual(radial1, radial2)
        XCTAssertNotEqual(radial1, radial3)
        XCTAssertNotEqual(linear1, radial1)
    }
}

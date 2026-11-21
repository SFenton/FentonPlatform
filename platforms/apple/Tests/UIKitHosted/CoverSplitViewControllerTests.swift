#if os(iOS)
import FentonAppleCore
import FentonUIKit
import UIKit
import XCTest

@MainActor
final class CoverSplitViewControllerTests: XCTestCase {
    func testCoverKeepsBothControllersAndRestoresTheLeadingPane() {
        let leading = UIViewController()
        let trailing = UIViewController()
        let split = FentonCoverSplitViewController(leading: leading)
        split.view.frame = CGRect(x: 0, y: 0, width: 900, height: 600)
        let geometry = FentonSplitGeometry(leadingWidth: 420, bandWidth: 20, trailingWidth: 460, isHinge: true)
        split.setTrailingController(trailing)
        split.layoutPanes(geometry: geometry, coversLeading: false, dividerColor: nil)
        XCTAssertEqual(leading.view.frame, CGRect(x: 0, y: 0, width: 420, height: 600))
        XCTAssertEqual(trailing.view.frame, CGRect(x: 440, y: 0, width: 460, height: 600))

        split.layoutPanes(geometry: geometry, coversLeading: true, dividerColor: nil)
        XCTAssertTrue(leading.parent === split)
        XCTAssertTrue(trailing.parent === split)
        XCTAssertEqual(leading.view.frame.width, 420)
        XCTAssertEqual(trailing.view.frame, split.view.bounds)
        XCTAssertEqual(leading.view.alpha, 0)
        XCTAssertFalse(leading.view.isUserInteractionEnabled)
        XCTAssertTrue(leading.view.accessibilityElementsHidden)

        split.layoutPanes(geometry: geometry, coversLeading: false, dividerColor: nil)
        XCTAssertEqual(trailing.view.frame.minX, 440)
        XCTAssertEqual(leading.view.alpha, 1)
        XCTAssertTrue(leading.view.isUserInteractionEnabled)
        XCTAssertFalse(leading.view.accessibilityElementsHidden)

        split.setTrailingController(nil)
        split.layoutPanes(geometry: nil, coversLeading: false, dividerColor: nil)
        XCTAssertNil(trailing.parent)
        XCTAssertNil(trailing.view.superview)
        XCTAssertTrue(leading.parent === split)
        XCTAssertEqual(leading.view.frame, split.view.bounds)
    }

    func testRightToLeftMirrorsAnAsymmetricSplit() {
        let leading = UIViewController()
        let trailing = UIViewController()
        let split = FentonCoverSplitViewController(leading: leading)
        split.view.semanticContentAttribute = .forceRightToLeft
        split.view.frame = CGRect(x: 0, y: 0, width: 900, height: 600)
        split.setTrailingController(trailing)
        split.layoutPanes(
            geometry: FentonSplitGeometry(leadingWidth: 420, bandWidth: 20, trailingWidth: 460, isHinge: true),
            coversLeading: false, dividerColor: nil
        )
        XCTAssertEqual(trailing.view.frame, CGRect(x: 0, y: 0, width: 460, height: 600))
        XCTAssertEqual(leading.view.frame, CGRect(x: 480, y: 0, width: 420, height: 600))
    }
}
#endif

#if os(iOS)
import FentonAppleCore
import UIKit

/// Two stable panes: the leading controller stays in place while the trailing
/// controller can fill its share of the window or cover both panes. The consumer
/// owns the routes, the decision to split, pane geometry and transition timing.
@MainActor
open class FentonCoverSplitViewController: UIViewController {
    private let leadingController: UIViewController
    private let divider = UIView()

    /// The installed detail controller, or nil while the leading controller is alone.
    public private(set) var trailingController: UIViewController?

    /// Optional automation identifier for the non-interactive divider.
    public var dividerAccessibilityIdentifier: String? {
        get { divider.accessibilityIdentifier }
        set { divider.accessibilityIdentifier = newValue }
    }

    /// Creates a split host with a persistent leading controller.
    ///
    /// - Parameter leading: The controller to keep when the detail opens, covers or closes.
    public init(leading: UIViewController) {
        self.leadingController = leading
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        divider.isUserInteractionEnabled = false
        divider.isAccessibilityElement = false
        divider.isHidden = true
        addChild(leadingController)
        leadingController.view.frame = view.bounds
        view.addSubview(leadingController.view)
        leadingController.didMove(toParent: self)
        view.addSubview(divider)
    }

    /// Attaches a detail controller without changing the leading controller.
    ///
    /// - Parameter controller: The replacement detail, or nil to detach it.
    public func setTrailingController(_ controller: UIViewController?) {
        loadViewIfNeeded()
        guard trailingController !== controller else { return }
        if let previous = trailingController {
            previous.willMove(toParent: nil)
            previous.view.removeFromSuperview()
            previous.removeFromParent()
        }
        trailingController = controller
        if let controller {
            addChild(controller)
            view.insertSubview(controller.view, belowSubview: divider)
            controller.didMove(toParent: self)
        }
    }

    /// Lays out the installed panes in the current bounds. Call again when the bounds change.
    ///
    /// - Parameters:
    ///   - geometry: Logical pane widths and divider band; nil when only the leading controller shows.
    ///   - coversLeading: Whether the detail fills the split and hides the leading pane
    ///     from sight, touch and accessibility without detaching it.
    ///   - dividerColor: Color for a hairline centered in the band, or nil for no stroke.
    ///   - animate: Optional closure that runs the pane updates in the consumer's animation.
    public func layoutPanes(
        geometry: FentonSplitGeometry?, coversLeading: Bool,
        dividerColor: UIColor?, animate: ((@escaping () -> Void) -> Void)? = nil
    ) {
        let bounds = view.bounds
        let split = trailingController == nil ? nil : geometry
        let covered = split != nil && coversLeading
        let rtl = view.effectiveUserInterfaceLayoutDirection == .rightToLeft
        let height = bounds.height
        let leadingFrame: CGRect
        let trailingFrame: CGRect
        if let split {
            leadingFrame = CGRect(x: rtl ? bounds.maxX - split.leadingWidth : bounds.minX,
                                  y: bounds.minY, width: split.leadingWidth, height: height)
            trailingFrame = covered ? bounds : CGRect(x: rtl ? bounds.minX : bounds.maxX - split.trailingWidth,
                                                      y: bounds.minY, width: split.trailingWidth, height: height)
            let midX = rtl ? bounds.maxX - split.leadingWidth - split.bandWidth / 2
                : bounds.minX + split.leadingWidth + split.bandWidth / 2
            divider.frame = CGRect(x: midX - 0.5, y: bounds.minY, width: 1, height: height)
        } else {
            leadingFrame = bounds
            trailingFrame = .zero
        }
        divider.isHidden = split == nil || covered
        divider.backgroundColor = dividerColor
        let apply = {
            self.leadingController.view.frame = leadingFrame
            self.trailingController?.view.frame = trailingFrame
            self.leadingController.view.alpha = covered ? 0 : 1
            self.leadingController.view.isUserInteractionEnabled = !covered
            self.leadingController.view.accessibilityElementsHidden = covered
        }
        if let animate { animate(apply) } else { apply() }
    }
}
#endif

#if os(iOS)
import SwiftUI
import UIKit

/// Fits an image inside the safe area, then lets it be pinched, panned and
/// double-tapped like Photos.
final class ZoomingImageScrollView: UIScrollView, UIScrollViewDelegate, UIGestureRecognizerDelegate {
    private enum Constants {
        static let maximumZoomScale: CGFloat = 4
        static let doubleTapZoomScale: CGFloat = 2.5
        static let doubleTapCount = 2
        static let half: CGFloat = 2
    }

    var image: UIImage? {
        didSet {
            presentation.image = image
            fittedArea = .zero
            setNeedsLayout()
        }
    }

    let presentation = ZoomCardPresentation()
    private let cardView = UIView()
    private lazy var tiltPan = UIPanGestureRecognizer(target: self, action: #selector(didDragCard(_:)))
    private var fittedArea: CGRect = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        delegate = self
        maximumZoomScale = Constants.maximumZoomScale
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        decelerationRate = .fast
        backgroundColor = .clear

        let surface = UIHostingConfiguration {
            ZoomCardSurface(presentation: presentation)
        }
        .margins(.all, 0)
        .background(.clear)
        .makeContentView()
        surface.frame = cardView.bounds
        surface.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        surface.clipsToBounds = false
        surface.isUserInteractionEnabled = false
        surface.accessibilityElementsHidden = true
        cardView.addSubview(surface)
        addSubview(cardView)

        tiltPan.maximumNumberOfTouches = 1
        tiltPan.delegate = self
        addGestureRecognizer(tiltPan)
        panGestureRecognizer.require(toFail: tiltPan)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(didDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = Constants.doubleTapCount
        addGestureRecognizer(doubleTap)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Bounds' origin is the scroll offset, so only size and insets mean a new fit.
        let area = CGRect(origin: .zero, size: bounds.size).inset(by: safeAreaInsets)
        if area != fittedArea {
            fit(in: area)
        }
        center()
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        cardView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        if zoomScale > minimumZoomScale { presentation.dragTilt = nil }
        center()
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === tiltPan else { return super.gestureRecognizerShouldBegin(gestureRecognizer) }
        let location = tiltPan.location(in: cardView)
        let translation = tiltPan.translation(in: cardView)
        let start = CGPoint(x: location.x - translation.x, y: location.y - translation.y)
        return presentation.allowsTilt && zoomScale <= minimumZoomScale && cardView.bounds.contains(start)
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        otherGestureRecognizer === pinchGestureRecognizer
    }

    @objc private func didDragCard(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began, .changed:
            guard presentation.allowsTilt, zoomScale <= minimumZoomScale, !isZooming else { return }
            let translation = recognizer.translation(in: cardView)
            presentation.dragTilt = CardTilt.drag(
                CGSize(width: translation.x, height: translation.y),
                in: cardView.bounds.size
            )
        default:
            withAnimation(.smooth(duration: 0.25)) { presentation.dragTilt = nil }
        }
    }

    /// Resets the zoom and sizes the image to the largest fit inside `area`.
    private func fit(in area: CGRect) {
        fittedArea = area
        zoomScale = minimumZoomScale
        guard let size = image?.size, size.width > .zero, size.height > .zero, area.width > .zero, area.height > .zero else {
            return
        }
        let scale = min(area.width / size.width, area.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        cardView.frame = CGRect(origin: .zero, size: fitted)
        contentSize = fitted
    }

    /// Keeps the image centered in the safe area while it is smaller than it.
    private func center() {
        let area = CGRect(origin: .zero, size: bounds.size).inset(by: safeAreaInsets)
        let horizontal = max((area.width - contentSize.width) / Constants.half, .zero)
        let vertical = max((area.height - contentSize.height) / Constants.half, .zero)
        let inset = UIEdgeInsets(
            top: safeAreaInsets.top + vertical,
            left: safeAreaInsets.left + horizontal,
            bottom: safeAreaInsets.bottom + vertical,
            right: safeAreaInsets.right + horizontal
        )
        if contentInset != inset {
            contentInset = inset
        }
    }

    @objc private func didDoubleTap(_ recognizer: UITapGestureRecognizer) {
        guard zoomScale == minimumZoomScale else {
            setZoomScale(minimumZoomScale, animated: true)
            return
        }
        let point = recognizer.location(in: cardView)
        let size = CGSize(width: bounds.width / Constants.doubleTapZoomScale, height: bounds.height / Constants.doubleTapZoomScale)
        let target = CGRect(
            x: point.x - size.width / Constants.half,
            y: point.y - size.height / Constants.half,
            width: size.width,
            height: size.height
        )
        zoom(to: target, animated: true)
    }
}
#endif

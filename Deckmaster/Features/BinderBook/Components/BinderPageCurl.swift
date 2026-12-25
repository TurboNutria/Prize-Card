#if os(iOS)
import SwiftUI
import UIKit

/// Two pages side by side with the spine in the middle, turned with UIKit's
/// page curl. The Duo's fold falls on the spine.
struct BinderPageCurl<Page: View>: UIViewControllerRepresentable {
    /// Even, as both sides of every leaf are shown.
    let pageCount: Int
    /// The spread shown, from 0: pages 2n and 2n + 1.
    @Binding var spread: Int
    @ViewBuilder let page: (Int) -> Page

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let controller = UIPageViewController(
            transitionStyle: .pageCurl,
            navigationOrientation: .horizontal,
            options: [.spineLocation: NSNumber(value: UIPageViewController.SpineLocation.mid.rawValue)]
        )
        controller.isDoubleSided = true
        controller.dataSource = context.coordinator
        controller.delegate = context.coordinator
        controller.view.backgroundColor = .clear
        controller.setViewControllers(context.coordinator.pages(forSpread: spread), direction: .forward, animated: false)
        return controller
    }

    func updateUIViewController(_ controller: UIPageViewController, context: Context) {
        context.coordinator.parent = self
        if spread != context.coordinator.shownSpread {
            // Turned by something other than a swipe over the spine.
            context.coordinator.shownSpread = spread
            controller.setViewControllers(context.coordinator.pages(forSpread: spread), direction: .forward, animated: false)
            return
        }
        // Cards added or removed elsewhere show on the pages already open.
        for case let host as PageHost in controller.viewControllers ?? [] {
            host.rootView = AnyView(page(host.index))
        }
    }

    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: BinderPageCurl
        /// The spread the controller has open.
        var shownSpread: Int

        init(parent: BinderPageCurl) {
            self.parent = parent
            shownSpread = parent.spread
        }

        func pages(forSpread spread: Int) -> [UIViewController] {
            let left = spread * BinderPages.Constants.pagesPerSpread
            return [left, left + 1].compactMap(page(at:))
        }

        private func page(at index: Int) -> UIViewController? {
            guard (0..<parent.pageCount).contains(index) else { return nil }
            return PageHost(index: index, rootView: AnyView(parent.page(index)))
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
            (viewController as? PageHost).flatMap { page(at: $0.index - 1) }
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
            (viewController as? PageHost).flatMap { page(at: $0.index + 1) }
        }

        func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            guard completed, let left = pageViewController.viewControllers?.first as? PageHost else { return }
            shownSpread = left.index / BinderPages.Constants.pagesPerSpread
            parent.spread = shownSpread
        }
    }

    /// A page, knowing where it sits in the binder.
    final class PageHost: UIHostingController<AnyView> {
        let index: Int

        init(index: Int, rootView: AnyView) {
            self.index = index
            super.init(rootView: rootView)
            view.backgroundColor = .clear
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("Pages are made in code")
        }
    }
}
#endif

//
//  CustomScrollView.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 30/10/25.
//

import SwiftUI
import UIKit

// MARK: - Custom ScrollView with Paging Support
/// A reusable SwiftUI wrapper for UIScrollView with support for:
/// - Paging
/// - Scroll offset binding
/// - Fade effect
/// - Programmatic scroll control
struct CustomScrollView<Content: View>: UIViewRepresentable {
    
    // SwiftUI view content to display inside the scroll view
    let content: Content
    
    // Binding for scroll position tracking
    @Binding var scrollOffset: CGPoint
    
    // Configuration
    let axis: Axis.Set
    var isPagingEnabled: Bool
    
    // Optional callbacks for external scroll control
    var onScrollToTop: ((Bool) -> Void)?
    var onScrollToBottom: ((Bool) -> Void)?
    var onScrollToPoint: ((CGPoint, Bool) -> Void)?
    
    // MARK: - Initializer
    init(
        axis: Axis.Set = .vertical,
        isPagingEnabled: Bool = false,
        scrollOffset: Binding<CGPoint>,
        onScrollToTop: ((Bool) -> Void)? = nil,
        onScrollToBottom: ((Bool) -> Void)? = nil,
        onScrollToPoint: ((CGPoint, Bool) -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.axis = axis
        self.isPagingEnabled = isPagingEnabled
        self._scrollOffset = scrollOffset
        self.onScrollToTop = onScrollToTop
        self.onScrollToBottom = onScrollToBottom
        self.onScrollToPoint = onScrollToPoint
        self.content = content()
    }
    
    // MARK: - Coordinator Setup
    func makeCoordinator() -> Coordinator {
        Coordinator(scrollOffset: $scrollOffset, axis: axis, isPaging: isPagingEnabled)
    }
    
    // MARK: - Create UIScrollView
    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.isPagingEnabled = isPagingEnabled
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = true
        
        // Enable bouncing only on the selected axis
        if axis == .horizontal {
            scrollView.alwaysBounceHorizontal = true
            scrollView.alwaysBounceVertical = false
        } else {
            scrollView.alwaysBounceVertical = true
            scrollView.alwaysBounceHorizontal = false
        }
        
        // Host SwiftUI content inside UIKit scroll view
        let hosting = UIHostingController(rootView: content)
        let hostView = hosting.view!
        hostView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(hostView)
        
        // Set up Auto Layout constraints for the content
        NSLayoutConstraint.activate([
            hostView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            hostView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            hostView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            hostView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            axis == .vertical
            ? hostView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
            : hostView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ].compactMap { $0 })
        
        // Assign references for fading and control
        context.coordinator.scrollView = scrollView
        context.coordinator.hostingView = hostView
        
        // MARK: Assign scroll control closures
        context.coordinator.scrollToTop = { [weak scrollView] animated in
            guard let scrollView = scrollView else { return }
            scrollView.setContentOffset(.zero, animated: animated)
            self.onScrollToTop?(animated)
        }
        context.coordinator.scrollToBottom = { [weak scrollView] animated in
            guard let scrollView = scrollView else { return }
            let offset = CGPoint(
                x: axis == .horizontal ? scrollView.contentSize.width - scrollView.bounds.width : 0,
                y: axis == .vertical ? scrollView.contentSize.height - scrollView.bounds.height : 0
            )
            scrollView.setContentOffset(offset, animated: animated)
            self.onScrollToBottom?(animated)
        }
        context.coordinator.scrollToPoint = { [weak scrollView] point, animated in
            guard let scrollView = scrollView else { return }
            scrollView.setContentOffset(point, animated: animated)
            self.onScrollToPoint?(point, animated)
        }
        
        return scrollView
    }
    
    // MARK: - Update UIScrollView Content
    func updateUIView(_ uiView: UIScrollView, context: Context) {
        // Update SwiftUI content inside the scroll view
        if let hosting = context.coordinator.hostingView?.next as? UIHostingController<Content> {
            hosting.rootView = content
        }
        
        // Keep scroll position in sync with SwiftUI binding
        if uiView.contentOffset != scrollOffset {
            uiView.setContentOffset(scrollOffset, animated: true)
        }
    }
}

//
//  Coordinator.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 30/10/25.
//


import SwiftUI
import UIKit

// MARK: - Coordinator
/// Acts as the bridge between SwiftUI and UIKit.
/// Handles scroll updates, fading effects, and programmatic scrolling.
class Coordinator: NSObject, UIScrollViewDelegate {
    
    // Binding to track scroll position (offset) in SwiftUI
    @Binding var scrollOffset: CGPoint
    
    // References to UIKit views (used for layout and fading)
    weak var hostingView: UIView?
    weak var scrollView: UIScrollView?
    
    // Scroll configuration
    let axis: Axis.Set
    let isPaging: Bool
    
    // Scroll control closures (for programmatic scrolling)
    var scrollToTop: ((Bool) -> Void)?
    var scrollToBottom: ((Bool) -> Void)?
    var scrollToPoint: ((CGPoint, Bool) -> Void)?
    
    // MARK: - Initializer
    init(scrollOffset: Binding<CGPoint>, axis: Axis.Set, isPaging: Bool) {
        self._scrollOffset = scrollOffset
        self.axis = axis
        self.isPaging = isPaging
    }
    
    // MARK: - Fade Effect Logic
    /// Applies a fade effect to scrollable content based on its distance from the visible area’s center.
    func applyFadeEffect(to scrollView: UIScrollView) {
        guard let hostView = hostingView else { return }
        let visibleRect = scrollView.visibleRect
        
        // Locate the container that holds the SwiftUI content
        if let containerView = hostView.subviews.first {
            for child in containerView.subviews {
                // Calculate distance between the visible area center and each child
                let distance = axis == .vertical
                    ? abs(visibleRect.midY - child.frame.midY)
                    : abs(visibleRect.midX - child.frame.midX)
                
                // Normalize distance to a 0–1 scale
                let normalized = min(distance / (visibleRect.height / 2), 1.0)
                
                // Apply fade: further from center → more transparent
                child.alpha = 1.0 - normalized * 0.7
            }
        }
    }
    
    // MARK: - UIScrollViewDelegate (iOS 17+)
    /// Called when scroll offset changes (modern API)
    @available(iOS 17.0, *)
    func scrollViewDidChangeContentOffset(_ scrollView: UIScrollView) {
        scrollOffset = scrollView.contentOffset
        applyFadeEffect(to: scrollView)
    }
    
    // MARK: - UIScrollViewDelegate (iOS < 17)
    /// Fallback delegate for older iOS versions
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if #available(iOS 17.0, *) {
            // iOS 17 uses `scrollViewDidChangeContentOffset`
        } else {
            scrollOffset = scrollView.contentOffset
            applyFadeEffect(to: scrollView)
        }
    }
}


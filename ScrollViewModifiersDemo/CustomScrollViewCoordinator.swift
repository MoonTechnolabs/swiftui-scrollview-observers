//
//  CustomScrollViewCoordinator.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 30/10/25.
//



import SwiftUI
import UIKit

// MARK: - Legacy Coordinator (Simplified Version)
/// A simpler coordinator version that supports basic fading and offset tracking.
class CustomScrollViewCoordinator<Content: View>: NSObject, UIScrollViewDelegate {
    var parent: CustomScrollView<Content>
    @Binding var scrollOffset: CGPoint
    var scrollView: UIScrollView?
    
    init(parent: CustomScrollView<Content>, scrollOffset: Binding<CGPoint>) {
        self.parent = parent
        self._scrollOffset = scrollOffset
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        scrollOffset = scrollView.contentOffset
        
        // Apply fade effect based on visible area
        let visibleRect = scrollView.visibleRect
        for view in scrollView.subviews {
            let viewFrame = view.frame
            let distance = abs(visibleRect.midY - viewFrame.midY)
            let normalizedDistance = min(distance / (visibleRect.height / 2), 1.0)
            view.alpha = 1.0 - normalizedDistance * 0.7
        }
    }
}
// MARK: - UIScrollView Helper Extension
extension UIScrollView {
    /// Computes the currently visible rectangle inside the scroll view.
    var visibleRect: CGRect { CGRect(origin: contentOffset, size: bounds.size) }
}







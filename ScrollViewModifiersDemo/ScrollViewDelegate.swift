//
//  ScrollViewDelegate.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 01/11/25.
//


import SwiftUI

// MARK: - Scroll View Delegate Protocol
/// A custom delegate protocol to mimic UIKit’s `UIScrollViewDelegate` behavior in SwiftUI (iOS 18+).
/// It provides callback methods for various scroll events like drag start, scroll end, deceleration, etc.
protocol ScrollViewDelegate: AnyObject {
    func scrollViewDidScroll(_ offset: CGPoint)
    func scrollViewWillBeginDragging()
    func scrollViewDidEndDragging(willDecelerate: Bool)
    func scrollViewWillBeginDecelerating()
    func scrollViewDidEndDecelerating()
    func scrollViewDidScrollToTop()
}

// MARK: - Optional Protocol Methods
/// These default implementations make the protocol methods optional to implement.
/// This means the conforming class can override only those it needs.
extension ScrollViewDelegate {
    func scrollViewDidScroll(_ offset: CGPoint) {}
    func scrollViewWillBeginDragging() {}
    func scrollViewDidEndDragging(willDecelerate: Bool) {}
    func scrollViewWillBeginDecelerating() {}
    func scrollViewDidEndDecelerating() {}
    func scrollViewDidScrollToTop() {}
}



// MARK: - ScrollView With Delegate (iOS 18+)
/// A SwiftUI ScrollView wrapper that provides delegate-style callbacks similar to UIKit’s UIScrollViewDelegate.
/// - Uses new iOS 18 `onScrollGeometryChange` and `onScrollPhaseChange` APIs.
/// - Reports events like scroll start, end, deceleration, and reaching top.
@available(iOS 18.0, *)
struct ScrollViewWithDelegate<Content: View>: View {
    let content: Content
    weak var delegate: ScrollViewDelegate? // Delegate reference (weak to avoid retain cycle)
    
    // Internal state tracking
    @State private var contentOffset: CGPoint = .zero
    @State private var lastOffset: CGPoint = .zero
    @State private var scrollPhase: ScrollPhase = .idle
    @State private var previousPhase: ScrollPhase = .idle
    @State private var isDecelerating: Bool = false
    
    // MARK: - Initializer
    init(delegate: ScrollViewDelegate? = nil, @ViewBuilder content: () -> Content) {
        self.delegate = delegate
        self.content = content()
    }
    
    // MARK: - Body
    var body: some View {
        ScrollView {
            content
        }
        // Track scroll offset changes
        .onScrollGeometryChange(for: CGPoint.self) { geometry in
            CGPoint(
                x: geometry.contentOffset.x,
                y: geometry.contentOffset.y
            )
        } action: { oldOffset, newOffset in
            handleScrollOffsetChange(oldOffset: oldOffset, newOffset: newOffset)
        }
        // Track scroll phase transitions (idle, tracking, dragging, decelerating, etc.)
        .onScrollPhaseChange { oldPhase, newPhase, context in
            handleScrollPhaseChange(oldPhase: oldPhase, newPhase: newPhase)
        }
    }
    
    // MARK: - Handle Scroll Offset Change
    /// Called whenever the user scrolls the view (offset changes).
    private func handleScrollOffsetChange(oldOffset: CGPoint, newOffset: CGPoint) {
        contentOffset = newOffset
        lastOffset = oldOffset
        
        // Notify delegate about scroll progress
        delegate?.scrollViewDidScroll(newOffset)
        
        // Detect scroll-to-top event (user scrolled back to y ≈ 0)
        if abs(newOffset.y) < 1 && abs(oldOffset.y) > 10 {
            delegate?.scrollViewDidScrollToTop()
        }
    }
    
    // MARK: - Handle Scroll Phase Change
    /// Called whenever the scroll phase changes (idle → dragging → decelerating → idle, etc.)
    private func handleScrollPhaseChange(oldPhase: ScrollPhase, newPhase: ScrollPhase) {
        previousPhase = oldPhase
        
        switch newPhase {
        case .idle:
            // User stopped interacting, scroll fully ended
            if oldPhase == .interacting {
                // Ended dragging (no deceleration)
                delegate?.scrollViewDidEndDragging(willDecelerate: false)
            } else if oldPhase == .decelerating {
                // Finished decelerating
                delegate?.scrollViewDidEndDecelerating()
                isDecelerating = false
            }
            
        case .tracking:
            // User has touched the screen but not yet started dragging
            break
            
        case .interacting:
            // User started dragging
            if oldPhase == .idle || oldPhase == .tracking {
                delegate?.scrollViewWillBeginDragging()
                isDecelerating = false
            }
            
        case .decelerating:
            // User released drag and view is slowing down
            if oldPhase == .interacting {
                isDecelerating = true
                delegate?.scrollViewDidEndDragging(willDecelerate: true)
                delegate?.scrollViewWillBeginDecelerating()
            }
            
        case .animating:
            // Programmatic scrolling (not user-driven)
            break
        }
    }
}



// MARK: - Example Delegate Implementation
/// Example delegate class implementing all scroll callbacks for demonstration.
class MyScrollDelegate: ScrollViewDelegate {
    func scrollViewDidScroll(_ offset: CGPoint) {
        print("📜 Scrolled to offset → x: \(offset.x), y: \(offset.y)")
    }
    
    func scrollViewWillBeginDragging() {
        print("🟡 Will begin dragging")
    }
    
    func scrollViewDidEndDragging(willDecelerate decelerate: Bool) {
        print("🔵 Did end dragging, will decelerate: \(decelerate)")
    }
    
    func scrollViewWillBeginDecelerating() {
        print("🟠 Will begin decelerating")
    }
    
    func scrollViewDidEndDecelerating() {
        print("🟢 Did end decelerating")
    }
    
    func scrollViewDidScrollToTop() {
        print("🔝 Scrolled to top")
    }
}





// MARK: - Example Usage of ScrollViewWithDelegate
/// Demonstrates how to use `ScrollViewWithDelegate` in a SwiftUI view.
struct ScrollViewWithObserver: View {
    let delegate = MyScrollDelegate()
    
    var body: some View {
        if #available(iOS 18.0, *) {
            // New scroll delegate-based implementation (iOS 18+)
            ScrollViewWithDelegate(delegate: delegate) {
                VStack(spacing: 20) {
                    ForEach(0..<50) { index in
                        Text("Item \(index)")
                            .frame(maxWidth: .infinity)
                            .frame(height: 100)
                            .background(Color.blue.opacity(0.3))
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
        } else {
            // Fallback for earlier iOS versions
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(0..<50) { index in
                        Text("Item \(index)")
                            .frame(maxWidth: .infinity)
                            .frame(height: 100)
                            .background(Color.blue.opacity(0.3))
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    ScrollViewWithObserver()
}

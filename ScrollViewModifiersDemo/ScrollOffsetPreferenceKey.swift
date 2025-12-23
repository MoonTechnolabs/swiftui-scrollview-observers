//
//  ScrollOffsetPreferenceKey.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 30/10/25.
//

import SwiftUI



// MARK: - ScrollOffset Preference Key
/// Used to share scroll offset values through SwiftUI’s preference system.
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGPoint = .zero
    static func reduce(value: inout CGPoint, nextValue: () -> CGPoint) {
        value = nextValue()
    }
}


// MARK: - ScrollItem Protocol
/// A protocol defining scrollable items that can be uniquely identified.
protocol ScrollItem: Identifiable, Equatable, Hashable {
    var id: Self { get }
}

/// Extend `Int` to conform to `ScrollItem`
/// This allows simple numeric identifiers to be used in scroll lists.
extension Int: ScrollItem {
    public var id: Int { self }
}

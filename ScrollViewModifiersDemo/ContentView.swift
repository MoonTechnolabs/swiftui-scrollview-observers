//
//  ContentView.swift
//  ScrollViewModifiersDemo
//
//  Created by Vatsal B on 30/10/25.
//

import SwiftUI

// MARK: - Example of Custom Scroll Integration
/// Demonstrates using your previously built `CustomScrollView` (UIKit-backed version)
/// along with scroll callbacks and item listing.
struct ContentView: View {
    @State private var scrollOffset: CGPoint = .zero
    @State private var visibleItems: [any ScrollItem] = []
    @State private var targetItem: Int? = nil

    var body: some View {
        VStack(spacing: 0) {
            // CustomScrollView (UIKit-style) integrated here
            CustomScrollView(
                scrollOffset: $scrollOffset,
                onScrollToTop: { animated in
                    print("🎉 Scrolled to TOP")
                },
                onScrollToBottom: { animated in
                    print("🎉 Scrolled to BOTTOM")
                },
                onScrollToPoint: { id, animated in
                    print("🎯 Scrolled to specific point: \(id)")
                }
            ) {
                ScrollViewContent(targetItem: $targetItem)
            }
            .frame(maxHeight: .infinity)
        }
    }
}





// MARK: - ScrollView Content Layout
/// Displays a list of scrollable items (used inside `CustomScrollView`).
struct ScrollViewContent: View {
    @Binding var targetItem: Int?
    
    var body: some View {
        LazyVStack(spacing: 16) {
            ForEach(0..<25, id: \.self) { index in
                ItemView(index: index)
            }
        }
        .padding(.vertical, 20)
    }
}





// MARK: - ScrollView Item View
/// Represents a single item cell in the scrollable list.
struct ItemView: View {
    let index: Int
    
    var body: some View {
        HStack {
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundStyle(.blue)
            
            VStack(alignment: .leading) {
                Text("Item \(index)")
                    .font(.headline)
                Text("Scroll transition demo")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(index)")
                .font(.title2.bold())
                .foregroundStyle(.green)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 10)
        .scaleEffect(0.95)
    }
}

#Preview {
    ContentView()
}

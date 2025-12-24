import SwiftUI
internal import CoreData

struct ReelScreen: View {

    @StateObject private var viewModel =
        ReelsViewModel(
            context: PersistenceController.shared.container.viewContext
        )

    @State private var currentIndex: Int = 0

    var body: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.reels.enumerated()), id: \.element.id) { index, reel in
                        ReelView(
                            reel: reel,
                            isActive: index == currentIndex,
                            viewModel: viewModel
                        )
                        .frame(width: geo.size.width,
                               height: geo.size.height)
                    }
                }
            }
            .scrollTargetBehavior(.paging)
            .onScrollGeometryChange(for: Int.self) { geometry in
                Int(round(geometry.contentOffset.y / geo.size.height))
            } action: { _, newIndex in
                currentIndex = max(0, min(newIndex, viewModel.reels.count - 1))
            }
            .ignoresSafeArea()
            .onAppear {
                viewModel.fetchReels()
            }
        }
    }
}

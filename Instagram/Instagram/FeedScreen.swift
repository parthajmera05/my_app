import SwiftUI
internal import CoreData

struct FeedScreen: View {
    @Environment(\.managedObjectContext) private var context
    @StateObject private var viewModel: FeedViewModel
    
    init() {
            _viewModel = StateObject(
                wrappedValue: FeedViewModel(
                    context: PersistenceController.shared.container.viewContext
                )
            )
        }

    var body: some View {
        
        VStack(spacing :0 ){
            HStack {
                Spacer()

                Text("Instagram")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)

                Spacer()
            }
            .padding(.vertical, 10)
            .background(Color.white)

            
            ScrollView {
                LazyVStack(spacing: 16) {
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    }
                    
                    if viewModel.errorMessage != nil && !viewModel.posts.isEmpty {
                        Text("You're offline. Showing saved posts. Pull to refresh.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .padding(.vertical, 4)
                    }
                    
                    ForEach(viewModel.posts) { post in
                        PostView(
                            post: post,
                            onLikeTapped: {
                                    viewModel.toggleLike(for: post.id)
                            }
                        )
                    }
                }
                .padding(.vertical)
            }
            .refreshable {
                viewModel.fetchFeed()
            }
            .onAppear {
                viewModel.fetchFeed()
            }
        }
    }
}

#Preview {
    FeedScreen()
}

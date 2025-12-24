import SwiftUI

struct HomeScreen: View {
    @Binding var isLoggedIn: Bool

    var body: some View {
        TabView {
            FeedScreen()
                .tabItem {
                    Image(systemName: "house")
                    Text("Feed")
                }

            ReelScreen()
                .tabItem {
                    Image(systemName: "play.circle")
                    Text("Reels")
                }
            
            ProfilePage(isLoggedIn: $isLoggedIn)
                .tabItem{
                    Image(systemName: "person.circle")
                    Text("Profile")
                }
        }
    }
}


#Preview {
    @Previewable @State var isLoggedIn = false
    HomeScreen(isLoggedIn: $isLoggedIn)
}

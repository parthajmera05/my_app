import SwiftUI

struct ProfilePage: View {

    @Binding var isLoggedIn: Bool

    var body: some View {
        VStack {
            Spacer()

            Text("Profile")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 40)

            Button(action: {
                isLoggedIn = false   // logout
            }) {
                Text("Logout")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(12)
                    .padding(.horizontal, 24)
            }

            Spacer()
        }
    }
}

#Preview {
    @Previewable @State var isLoggedIn = true
    ProfilePage(isLoggedIn: $isLoggedIn)
}

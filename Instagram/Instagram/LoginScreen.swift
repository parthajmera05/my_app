import SwiftUI

struct LoginScreen: View {
    
    
    @Binding var isLoggedIn: Bool
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String = ""

    func validate() -> Bool {
        errorMessage = ""

        if email.isEmpty {
            errorMessage = "Email cannot be empty"
            return false
        }
        
        if !email.contains("@") {
            errorMessage = "Not a valid email."
            return false
        }

        if password.isEmpty {
            errorMessage = "Password cannot be empty"
            return false
        }
        
        return true
    }

    func handleLogin() {
        guard validate() else { return }

        if email == "user@example.com" && password == "password123" {
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            isLoggedIn = true
            print("Login successful.....")
            errorMessage = ""
        } else {
            errorMessage = "Invalid credentials"
        }
    }
    
    func fadeError() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                errorMessage = ""
            }
        }
    }


    var body: some View {
        VStack(spacing: 20) {
            Text("Instagram")
                .font(.largeTitle)
                .bold()

            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray)
                )

            SecureField("Password", text: $password)
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray)
                )
            
            Button("Login") {
                handleLogin()
                if !errorMessage.isEmpty {
                    fadeError()
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.title2)
            }

           
        }
        .padding()
    }
}

#Preview {
    @Previewable @State var isLoggedIn = false
    LoginScreen(isLoggedIn: $isLoggedIn)
}


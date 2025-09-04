
import SwiftUI
import Auth

struct LoginScreen: View {
    
    @Environment(\.authClient) private var authClient
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String?
    @State private var isRegisterPresented: Bool = false
    
    private var isFormValid: Bool {
        !password.isEmptyOrWhiteSpace && email.isEmail
    }
    
    private func login() async {
        do {
            try await authClient.signIn(email: email, password: password)
            print("Login Success!")
        }
        catch let error as Auth.AuthError {
            switch error {
                case .api(let apiError):
//                    if let errorMessage = apiError.errorDescription {
//                        self.errorMessage = errorMessage
//                    }
                    self.errorMessage = apiError.message
                default:
                    self.errorMessage = "Authentication Error \(error)"
            }
        }
        catch {
            self.errorMessage = "Authentication failed."
        }
    }
    
    var body: some View {
        Form {
            TextField("Enter email", text: $email)
                .textInputAutocapitalization(.never)
            SecureField("Enter password", text: $password)
            HStack {
                Button("Login") {
                    Task {
                        await login()
                    }
                }.disabled(!isFormValid)
                Spacer()
                Button("Register") {
                    isRegisterPresented = true
                }
            }.buttonStyle(.borderless)
            
            
            if let errorMessage {
                Text(errorMessage)
            }
        }
        .navigationTitle("Login")
        .sheet(isPresented: $isRegisterPresented, content: {
            NavigationStack {
                RegisterScreen()
            }
        })
    }
}

#Preview {
    LoginScreen()
        .environment(\.authClient, .development)
}

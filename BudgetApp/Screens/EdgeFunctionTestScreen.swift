
import SwiftUI

struct EdgeFunctionTestScreen: View {
    
    @Environment(\.supabaseClient) private var supabaseClient
    
    var body: some View {
        VStack {
            Button("Invoke Hello Edge Function") {
                Task {
                    let result: [String: String] = try await supabaseClient.functions.invoke("hello", options: .init(body: ["name": "John Doe"]))
                    print(result)
                }
            }
        }
    }
}

#Preview {
    EdgeFunctionTestScreen()
        .environment(\.supabaseClient, .development)
}

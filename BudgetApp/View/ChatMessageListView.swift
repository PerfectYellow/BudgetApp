
import SwiftUI

struct ChatMessageListView: View {
    
    let chatMessages: [ChatMessage]
    @Environment(\.supabaseClient) private var supabaseClient
    
    private func isChatMessageFromCurrentUser(_ chatMessage: ChatMessage) -> Bool {
        
        guard let currentUser = supabaseClient.auth.currentUser else {
            return false
        }
        
        return currentUser.id == chatMessage.userId
    }
    
    var body: some View {
        ScrollView {
            VStack {
                ForEach(chatMessages) { chatMessage in
                    VStack {
                        if isChatMessageFromCurrentUser(chatMessage) {
                            HStack {
                                Spacer()
                                ChatMessageView(chatMessage: chatMessage, direction: .right, color: .blue)
                            }
                        } else {
                            HStack {
                                ChatMessageView(chatMessage: chatMessage, direction: .left, color: .gray)
                                Spacer()
                            }
                        }
                        
                        Spacer().frame(height: 40)
                        
                    }.id(chatMessage.id)
                }
            }
        }
    }
}

#Preview {
    ChatMessageListView(chatMessages: [ChatMessage(text: "Hello World!", userId: UUID(uuidString: "4e9f5cca-0af1-453f-83af-9b2beb12f69d")!, email: "johndoe@gmail.com")])
        .environment(\.supabaseClient, .development)
}

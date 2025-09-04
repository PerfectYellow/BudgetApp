
import Foundation
import Supabase

extension AuthClient {
    
    static var development: AuthClient {
        SupabaseClient.development.auth
    }
}

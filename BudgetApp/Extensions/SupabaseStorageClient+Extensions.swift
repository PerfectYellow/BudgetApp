
import Foundation
import Supabase

extension SupabaseStorageClient {
    
    static var development: SupabaseStorageClient {
        SupabaseClient.development.storage
    }
}

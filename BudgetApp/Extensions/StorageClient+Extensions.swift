
import Foundation
import Supabase

extension SupabaseStorageClient {
    
    func upload(data: Data, uniqueFileName: String, options: FileOptions) async throws -> String? {
        
        let response = try await self
            .from("receipts")
            .upload(
                path: "private/\(uniqueFileName)",
                file: data,
                options: options
            )
        
        return response.path
    }
    
}

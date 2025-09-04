
import Foundation
import SwiftUI
import Supabase

extension EnvironmentValues {
    @Entry var supabaseClient: SupabaseClient = .init(
        supabaseURL: URL(string: "https://vugyyxyistrrfueupyup.supabase.co")!,
        supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ1Z3l5eHlpc3RycmZ1ZXVweXVwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYxMjE3NTEsImV4cCI6MjA3MTY5Nzc1MX0.5mwsytHcPcdN6lvRVGWHQ3ODmRoaHPw-ew1NyOo1ASM"
    )
    
    @Entry var op: Int = 9
}

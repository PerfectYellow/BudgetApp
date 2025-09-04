//
//  SupabaseEnvironmentKey.swift
//  BudgetApp
//
//  Created by Mohammad Afshar on 01/09/2025.
//

import Foundation
import SwiftUI
import Supabase

struct SupabaseEnvironmentKey: EnvironmentKey {
    static var defaultValue: SupabaseClient = .development
}

extension EnvironmentValues {
//    var supabaseClient: SupabaseClient {
//        get { self[SupabaseEnvironmentKey.self] }
//        set { self[SupabaseEnvironmentKey.self] = newValue }
//    }
}

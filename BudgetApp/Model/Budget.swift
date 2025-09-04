//
//  Budget.swift
//  BudgetApp
//
//  Created by Mohammad Afshar on 01/09/2025.
//

import Foundation

struct Budget: Codable, Identifiable {
    var id: Int?
    var name: String
    var limit: Double
    var userId: UUID
    var expenses: [Expense]?
    
    private enum CodingKeys: String, CodingKey {
        case id = "id"
        case name = "name"
        case limit = "limit"
        case userId = "user_id"
    }
    
}

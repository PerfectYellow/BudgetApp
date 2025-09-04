

import Foundation

enum BudgetError: LocalizedError {
    
    case invalidBudgetId
    
    var errorDescription: String? {
        switch self {
            case .invalidBudgetId:
                return "Expense does not have a valid budget ID."
        }
    }
    
}

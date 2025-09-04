

import Foundation

enum ExpenseError: LocalizedError {
    
    case invalidExpenseId
    
    var errorDescription: String? {
        switch self {
            case .invalidExpenseId:
                return "Expense does not have a valid ID."
        }
    }
    
}

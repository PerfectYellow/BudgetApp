//
//  ExpenseTrackerStore.swift
//  BudgetApp
//
//  Created by Mohammad Afshar on 03/09/2025.
//

import Foundation
import Observation
import Supabase

@Observable
class ExpenseTrackerStore {
    
    private(set) var budgets: [Budget] = []
    private(set) var tags: [Tag] = []
    
    var supabaseClient: SupabaseClient
    
    init(supabaseClient: SupabaseClient) {
        self.supabaseClient = supabaseClient
    }
    
    func loadBudgets() async throws {
        
        budgets = try await supabaseClient
            .from("budgets")
            .select()
            .execute()
            .value
    }
    
    func addBudget(_ budget: Budget) async throws {
        
        let newBudget: Budget = try await supabaseClient
            .from("budgets")
            .insert(budget)
            .select()
            .single()
            .execute()
            .value
        
        budgets.append(newBudget)
    }
    
    func deleteBudget(_ budget: Budget) async throws {
        
        guard let id = budget.id else { return }
        
        try await supabaseClient
            .from("budgets")
            .delete()
            .eq("id", value: id)
            .execute()
        
        // remove budget from budgets array
        budgets = budgets.filter { $0.id! != id }
    }
    
    func updateBudget(id: Int, updatedValues: Budget) async throws {
        
        let updatedBudget: Budget = try await supabaseClient
            .from("budgets")
            .update(updatedValues)
            .eq("id", value: id)
            .select()
            .single()
            .execute()
            .value
        
        // Find the index of the budget with the matching ID
        guard let index = budgets.firstIndex(where: { $0.id == updatedBudget.id }) else {
            throw BudgetError.invalidBudgetId
        }
        
        budgets[index].name = updatedBudget.name
        budgets[index].limit = updatedBudget.limit

    }
    
    func addExpense(expense: Expense, tags: [Tag]) async throws {
        
        var newExpense: Expense = try await supabaseClient
            .from("expenses")
            .insert(expense)
            .select()
            .single()
            .execute()
            .value
        
        // save tags and expense in expenses_tags table
        for tag in tags {
            try await supabaseClient
                .from("expenses_tags")
                .insert(["expense_id": newExpense.id, "tag_id": tag.id])
                .execute()
        }
        
        // Find the index of the budget with the matching ID
        guard let index = budgets.firstIndex(where: { $0.id == expense.budgetId }) else {
            throw BudgetError.invalidBudgetId
        }
        
        newExpense.tags = tags
        budgets[index].expenses?.append(newExpense)
    }
    
    
    func loadExpenses(by budgetId: Int) async throws {
        
        let expenses: [Expense] = try await supabaseClient
            .from("expenses")
            .select("id, name, amount, budget_id, receipt_path, tags(id, name)")
            .eq("budget_id", value: budgetId)
            .execute()
            .value
        
        // Find the index of the budget with the matching ID
        guard let index = budgets.firstIndex(where: { $0.id == budgetId }) else {
            throw BudgetError.invalidBudgetId
        }
        
        budgets[index].expenses = expenses
    }
    
    func deleteExpense(_ expense: Expense) async throws {
        
        guard let expenseId = expense.id else {
            throw ExpenseError.invalidExpenseId
        }
        
        try await supabaseClient
            .from("expenses")
            .delete()
            .eq("id", value: expenseId)
            .execute()
        
        // Find the index of the budget with the matching ID
        guard let index = budgets.firstIndex(where: { $0.id == expense.budgetId }) else {
            throw BudgetError.invalidBudgetId
        }
        
        budgets[index].expenses = budgets[index].expenses?.filter { $0.id != expenseId }
    }
    
    func updateExpense(expenseId: Int, updatedValues: Expense, tags: [Tag]) async throws {
        
        var updatedExpense: Expense = try await supabaseClient
            .from("expenses")
            .update(updatedValues)
            .eq("id", value: expenseId)
            .select()
            .single()
            .execute()
            .value
        
        // delete from expense_tags using expense_id
        try await supabaseClient
            .from("expenses_tags")
            .delete()
            .eq("expense_id", value: updatedExpense.id)
            .execute()
        
        // insert new tags
        for tag in tags {
            try await supabaseClient
                .from("expenses_tags")
                .insert(["expense_id": updatedExpense.id, "tag_id": tag.id])
                .execute()
        }
        
        // Find the index of the budget with the matching ID
        guard let budgetIndex = budgets.firstIndex(where: { $0.id == updatedExpense.budgetId }) else {
            throw BudgetError.invalidBudgetId
        }
        
        guard let expenseIndex = budgets[budgetIndex].expenses?.firstIndex(where: { $0.id == updatedExpense.id }) else {
            throw ExpenseError.invalidExpenseId
        }
        
        updatedExpense.tags = tags
        budgets[budgetIndex].expenses?[expenseIndex] = updatedExpense
    }
    
    func loadTags() async throws {
        tags = try await supabaseClient
            .from("tags")
            .select()
            .execute()
            .value
    }
    
    func createTag(tag: Tag) async throws {
        
        let newTag: Tag = try await supabaseClient
            .from("tags")
            .insert(tag)
            .select()
            .single()
            .execute()
            .value
        
        tags.insert(newTag, at: 0)
    }
}

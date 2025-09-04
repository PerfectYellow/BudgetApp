
import SwiftUI

struct ExpenseListView: View {
    
    let expenses: [Expense]
    @State private var selectedExpense: Expense?
    @Environment(ExpenseTrackerStore.self) private var store
    
    private var total: Double {
        expenses.reduce(0) { result, expense in
            result + expense.amount
        }
    }
    
    private func deleteExpense(_ indexSet: IndexSet) {
        
        guard let index = indexSet.first else { return }
        let expense = expenses[index]
        
        Task {
            do {
                try await store.deleteExpense(expense)
            } catch {
                print(error)
            }
        }
        
    }
    
    var body: some View {
        List {
            if !expenses.isEmpty {
                HStack {
                    Spacer()
                    Text("Total: ")
                    Text(total, format: .currency(code: Locale.currencyCode))
                    Spacer()
                }.bold()
            }
            
            ForEach(expenses) { expense in
                ExpenseCellView(expense: expense)
                    .onTapGesture {
                        // set the expense that needs to be updated
                        selectedExpense = expense
                    }
            }.onDelete(perform: deleteExpense)
        }
        .sheet(item: $selectedExpense) { selectedExpense in
            ExpenseDetailScreen(expense: selectedExpense)
                .presentationDetents([.medium])
        }
    }
}

struct ExpenseCellView: View {
    
    let expense: Expense
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(expense.name)
                
                if let tags = expense.tags, !tags.isEmpty {
                    TagListView(tags: tags, selectedTags: .constant([]))
                        .font(.caption2)
                }
                
                if expense.receiptPath != nil {
                    Image(systemName: "paperclip")
                }
            }
            Spacer()
            Text(expense.amount, format: .currency(code: Locale.currencyCode))
        }
        
        .contentShape(Rectangle())
    }
}

#Preview {
    ExpenseListView(expenses: [Expense(id: 1, name: "Bread", amount: 4.50, budgetId: 9, tags: [Tag(id: 1, name: "Groceries")]),Expense(id: 2, name: "Airfare", amount: 500.00, budgetId: 9, tags: [Tag(id: 2, name: "Travel"), Tag(id: 3, name: "Vacation")])])
        .environment(ExpenseTrackerStore(supabaseClient: .development))
}



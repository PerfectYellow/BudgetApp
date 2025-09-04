
import SwiftUI

struct BudgetDetailScreen: View {
    
    let budget: Budget
    
    @State private var name: String = ""
    @State private var limit: Double?
    @State private var isPresented: Bool = false
    @State private var loadingStatus: LoadingStatus = .idle
    
    @Environment(ExpenseTrackerStore.self) private var store
    
    
    init(budget: Budget) {
        self.budget = budget
        self.name = budget.name
        self.limit = budget.limit
    }
    
    private func updateBudget() async {
        
        guard let limit = limit,
              let id = budget.id
        else { return }
        
        let updatedValues = Budget(name: name, limit: limit, userId: UUID())
        
        do {
            try await store.updateBudget(id: id, updatedValues: updatedValues)
        } catch {
            print(error)
        }
        
    }
    
    var body: some View {
        
        Form {
            TextField("Enter name", text: $name)
            TextField("Enter limit", value: $limit, format: .number)
            Button("Update") {
                Task {
                    await updateBudget()
                }
            }
            
            Section("Expenses") {
                
                switch loadingStatus {
                    case .idle:
                        EmptyView()
                    case .loading:
                        ProgressView("Loading...")
                    case .success:
                        if let expenses = budget.expenses, !expenses.isEmpty {
                            ExpenseListView(expenses: expenses)
                        } else {
                            ContentUnavailableView("No expenses found.", systemImage: "square")
                        }
                    case .failure(let error):
                        Text(error.localizedDescription)
                            .font(.caption2)
                            .foregroundStyle(.red)
                }
                
                
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            
        }
        .task {
            
            guard let budgetId = budget.id else { return }
            
            do {
                loadingStatus = .loading
                try await store.loadExpenses(by: budgetId)
                loadingStatus = .success
            } catch {
                loadingStatus = .failure(error)
            }
            
        }
        .onAppear(perform: {
            name = budget.name
            limit = budget.limit
        })
        .navigationTitle(budget.name)
        .sheet(isPresented: $isPresented, content: {
            NavigationStack {
                AddExpenseScreen(budget: budget)
            }
        })
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add Expense") {
                    isPresented = true
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        BudgetDetailScreen(budget: Budget(name: "Groceries", limit: 500, userId: UUID()))
    }.environment(ExpenseTrackerStore(supabaseClient: .development))
}

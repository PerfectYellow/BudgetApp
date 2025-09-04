
import SwiftUI

struct BudgetListScreen: View {
    
    @State private var isPresented: Bool = false
    @State private var isSettingsPresented: Bool = false
    @State private var isChatPresented: Bool = false
    
    @Environment(ExpenseTrackerStore.self) private var store
    
    var body: some View {
        List {
            ForEach(store.budgets) { budget in
                NavigationLink {
                    BudgetDetailScreen(budget: budget)
                } label: {
                    BudgetCellView(budget: budget)
                }
            }.onDelete(perform: { indexSet in
                guard let index = indexSet.last else { return }
                let budget = store.budgets[index]
                Task {
                    do {
                        try await store.deleteBudget(budget)
                    } catch {
                        print(error)
                    }
                }
            })
        }
        .navigationBarBackButtonHidden()
        .task {
            do {
                try await store.loadBudgets()
            } catch {
                print(error)
            }
        }
        .navigationTitle("Budgets")
        .toolbar(content: {
            
            ToolbarItem(placement: .topBarLeading) {
                Button(action: {
                    isSettingsPresented = true
                }, label: {
                    Image(systemName: "gear")
                })
            }
            
            
            ToolbarItem(placement: .topBarLeading) {
                Button(action: {
                    isChatPresented = true
                }, label: {
                    Image(systemName: "bubble.left.and.text.bubble.right")
                })
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add New") {
                    isPresented = true
                }
            }
        })
        .sheet(isPresented: $isChatPresented, content: {
            NavigationStack {
                ChatScreen()
            }
        })
        .sheet(isPresented: $isSettingsPresented, content: {
            SettingsScreen()
        })
        .sheet(isPresented: $isPresented, content: {
            NavigationStack {
                AddBudgetScreen()
            }
        })
    }
}

#Preview {
    NavigationStack {
        BudgetListScreen()
    }.environment(ExpenseTrackerStore(supabaseClient: .development))
}

struct BudgetCellView: View {
    
    let budget: Budget
    
    var body: some View {
        HStack {
            Text(budget.name)
            Spacer()
            Text(budget.limit, format: .currency(code: Locale.currencyCode)) 
        }
    }
}

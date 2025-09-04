
import SwiftUI
import Supabase

struct ExpenseDetailScreen: View {
    
    let expense: Expense
    
    @Environment(\.dismiss) private var dismiss
    @Environment(ExpenseTrackerStore.self) private var store
    @Environment(\.storageClient) private var storageClient
    
    @State private var name: String = ""
    @State private var amount: Double?
    @State private var imageData: Data?
    @State private var loading: Bool = false
    @State private var selectedTags: Set<Tag> = []
    
    private func updateExpense() async {
        
        guard let expenseId = expense.id,
              let amount = amount else { return }
        
        let updatedExpenseValues = Expense(name: name, amount: amount, budgetId: expense.budgetId)
        
        do {
            try await store.updateExpense(expenseId: expenseId, updatedValues: updatedExpenseValues, tags: Array(selectedTags))
            dismiss()
        } catch {
            print("Expense was not updated \(error)")
        }
    }
    
    private func loadReceipt() async throws {
        
        guard let receiptPath = expense.receiptPath else { return }
        
        imageData = try await storageClient
                .from("receipts")
                .download(path: receiptPath)
    }
    
    var body: some View {
        Form {
            TextField("Expense name", text: $name)
            TextField("Expense amount", value: $amount, format: .currency(code: "USD"))
            
            AddTagsView(tags: store.tags, selectedTags: $selectedTags, onTagAdded: store.createTag)
            
            HStack {
                Button("Cancel") {
                    print("dismiss")
                    dismiss()
                }
                Spacer()
                Button("Update") {
                    Task {
                        await updateExpense()
                    }
                }.buttonStyle(.borderedProminent)
            }
            
            if loading {
                ProgressView("Loading...")
            } else {
                HStack {
                    Spacer()
                    // display the expense
                    if let imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                    Spacer()
                }
            }
            
        }
        .task {
            
            loading = true
            
            do {
                try await loadReceipt()
                try await store.loadTags()
            } catch {
                print(error)
            }
            
            loading = false
        }
        .onAppear(perform: {
            name = expense.name
            amount = expense.amount
            selectedTags = Set(expense.tags ?? [])
        })
    }
}

#Preview {
    ExpenseDetailScreen(expense: Expense(id: 21, name: "Rental car", amount: 120, budgetId: 9))
        .environment(ExpenseTrackerStore(supabaseClient: .development))
        .environment(\.storageClient, .development)
}


import Foundation

extension String {
    
    var isEmptyOrWhiteSpace: Bool {
        self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var isEmail: Bool {
        
        guard !self.isEmptyOrWhiteSpace else { return false }
        
        // Define a simplified regular expression pattern for an email
        let emailRegEx = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPredicate.evaluate(with: self)
    }
    
    var username: String {
        // Split the email string into components separated by "@"
        let components = self.split(separator: "@")
        // Ensure there are at least two components: the username and the domain
        guard let username = components.first else {
            return ""
        }
        // Return the username as a string
        return String(username)
    }
    
}

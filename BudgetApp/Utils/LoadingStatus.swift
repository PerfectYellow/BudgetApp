
import Foundation

enum LoadingStatus {
    case idle
    case loading
    case success
    case failure(Error)
}

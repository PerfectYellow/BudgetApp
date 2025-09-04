
import Foundation
import Observation

enum Route {
    case login
    case budgets
}

@Observable
class Router {
    var routes: [Route] = []
}

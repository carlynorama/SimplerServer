import Hummingbird


protocol TurnipContext:ChildRequestContext {
    var theTurnipNews:String? { get set }
}

struct MyTurnipContext:TurnipContext {
    //inferred from initializer in this example. 
    //typealias ParentContext = AppRequestContext
    var coreContext: Hummingbird.CoreRequestContextStorage
    var theTurnipNews:String?
    

    init(context: AppRequestContext) throws {
        self.coreContext = context.coreContext
        self.theTurnipNews = nil
    }

    // mutating func updateNews(message:String) {
    //     theTurnipNews = message
    // }
    
}
import Hummingbird

struct MyClownContext:ChildRequestContext {
    //inferred from initializer in this example. 
    //typealias ParentContext = AppRequestContext
    var coreContext: Hummingbird.CoreRequestContextStorage

    init(context: AppRequestContext) throws {
        self.coreContext = context.coreContext
    }

    

    
}
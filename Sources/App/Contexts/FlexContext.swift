
import Hummingbird

struct FlexContext:ChildRequestContext {
    //inferred from initializer in this example. 
    //typealias ParentContext = AppRequestContext
    var coreContext: Hummingbird.CoreRequestContextStorage
    var requestDecoder: FlexDecoder { .init() }

    init(context: AppRequestContext) throws {
        print("Making a Flex Context")
        self.coreContext = context.coreContext
    }
    
}
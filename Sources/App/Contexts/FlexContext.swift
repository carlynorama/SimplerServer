
import Hummingbird

//This requires a minimal set of values
// Logger, 
// request decoder, 
// response encoder and the resolved endpoint path.

struct FlexContext:ChildRequestContext {
    //inferred from initializer in this example. 
    //typealias ParentContext = AppRequestContext
    var coreContext: Hummingbird.CoreRequestContextStorage
    var requestDecoder: FlexDecoder { .init() }
    var responseEncoder: FlexEncoder { .init() }

    init(context: AppRequestContext) throws {
        print("Making a Flex Context")
        self.coreContext = context.coreContext
    }
    
}
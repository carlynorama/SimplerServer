import Hummingbird

//https://docs.hummingbird.codes/2.0/documentation/hummingbird/middlewareguide
// Middleware can be used to edit requests before they are forwarded to the 
// router, edit the responses returned by the route handlers or even shortcut 
// the router and return their own responses. Middleware is added to the 
// application as follows.

// All middleware has to conform to the protocol RouterMiddleware. This requires
// one function handle(_:context:next) to be implemented. At some point in 
// this function unless you want to shortcut the router and return your own 
// response you should call next(request, context) to continue down the 
// middleware stack and return the result, or a result processed by your 
// middleware.

struct TurnipMiddleware<Context: RequestContext>:RouterMiddleware {
    public func handle(_ request: Request, context: Context, next: (Request, Context) async throws -> Response) async throws -> Response {
        print("I love turnips. I will plant some more.", )
        //print(request.description)
        
        let context_to_pass = context
        //if was a TurnipContext
        // if let currentNews = context_to_pass.theTurnipNews {
        //     context_to_pass.theTurnipNews = "\(currentNews)... and more"
        // }
        // pass request onto next middleware or the router and return response
        return try await next(request, context_to_pass)
    }

    
}
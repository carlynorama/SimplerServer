import Hummingbird

struct MessageFromTheTurnip:ResponseEncodable {
    let message:String
}

struct TurnipController<Context: RequestContext> {
    //the name of this variable doesn't matter.
    //that it's a RouteCollection does. 
    var routes: RouteCollection<Context> {
        let routes = RouteCollection(context: Context.self)
        routes.get(use:home)
        routes.get("chomp", use: chomp)
        routes.group("planting")
            .add(middleware: TurnipMiddleware())
            .get(use: {_, _ in "show a list of turnip plantings"})
            .get("{id}", use: {_, context in "show planting with id:\(context.parameters.get("id") ?? "no ID")"})
            //.post(use: login)
        routes.get("meditation", use: meditate)
        routes.post("poke") { _, _ -> EditedResponse in
            return .init(
                status: .accepted,
                headers: [.contentType: "application/json"],
                response: #"{"bruised": "false"}"#
            )
        }
        return routes
    }

    @Sendable func home(request: Request, context:Context) async throws -> MessageFromTheTurnip {
        return MessageFromTheTurnip(message: "I am the Turnip. I am here.")
    }

    @Sendable func chomp(request: Request, context:Context) async throws -> MessageFromTheTurnip {
        return MessageFromTheTurnip(message: "CHOMP!!")
    }

    @Sendable func meditate(request: Request, context:Context) async throws -> Response {
        let size = 12
        let responseBody = ResponseBody { writer in
        for _ in 0..<10 {
            try await Task.sleep(for: .seconds(1))
            let buffer = (0..<size).map { _ in UInt8.random(in: 0...255) }
            try await writer.write(ByteBuffer(bytes:buffer))
        }
        try await writer.finish(nil)
        }
        
        //TODO: This needs some headers? 
        return Response(status: .ok, 
        headers: [:], body: responseBody)
    }

    /// Basic responder that just returns "Hello" in body


    // @Sendable func poke(request: Request, context:Context) -> ResponseGenerator {
    //     return .init(
    //         status: .accepted,
    //         headers: [.contentType: "application/json"],
    //         response: #"{"test": "value"}"#
    //     )  
    // }

    // @Sendable func testPost<E:EditedResponse>(request: Request, context:Context) async throws -> EditedResponse {
    //     return .init(
    //         status: .accepted,
    //         headers: [.contentType: "application/json"],
    //         response: #"{"test": "value"}"#
    //     )   
    // }

}
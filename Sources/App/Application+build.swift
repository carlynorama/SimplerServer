import Hummingbird
import Logging
import PostgresNIO
import OpenAPIHummingbird

/// Application arguments protocol. We use a protocol so we can call
/// `buildApplication` inside Tests as well as in the App executable. 
/// Any variables added here also have to be added to `App` in App.swift and 
/// `TestArguments` in AppTest.swift
public protocol AppArguments {
    var hostname: String { get }
    var port: Int { get }
    var logLevel: Logger.Level? { get }
    //TODO: Switch to a MemoryType enum? 
    var inMemoryTesting: Bool { get }
}



// Request context used by application
//typealias AppRequestContext = BasicRequestContext
typealias AppRequestContext = ChannelRequestContext

///  Build application
/// - Parameter arguments: application arguments
public func buildApplication(_ arguments: some AppArguments) async throws -> some ApplicationProtocol {
    //merge is the better choice? TODO: read up 
    let environment = try await Environment().merging(with: .dotEnv())
    let testVar = environment.get("TEST")
    print(testVar ?? "dot env failed")

    let logger = {
        var logger = Logger(label: "SimplerServer")
        logger.logLevel = 
            arguments.logLevel ??
            environment.get("LOG_LEVEL").flatMap { Logger.Level(rawValue: $0) } ??
            .info
        return logger
    }()


    //var postgresClient: PostgresClient?
    var postgresRepository: TodoPostgresRepository?
    let router: Router<AppRequestContext>
    if !arguments.inMemoryTesting {
        if let dbConfig = DBConfig.init(from: environment) {
            let client = PostgresClient(
                configuration: .init(host: dbConfig.host, username: dbConfig.user, password: dbConfig.password, database: dbConfig.dbname, tls: .disable),
                backgroundLogger: logger
            )
            let repository = TodoPostgresRepository(client: client, logger: logger)
            postgresRepository = repository
            router = buildRouter(repository)
        } else {
            throw DBConfigError.configCouldNotBeLoaded
        }
    } else {
        router = buildRouter(TodoMemoryRepository())
    }

    var app = Application(
        router: router,
        configuration: .init(
            address: .hostname(arguments.hostname, port: arguments.port),
            serverName: "SimplerServer"
        ),
        logger: logger
    )

    if let postgresRepository {
        app.addServices(postgresRepository.client)
        app.beforeServerStarts {
            try await postgresRepository.createTable()
        }
    }
    return app
}

/// Build router
/// Build router
func buildRouter(_ repository: some TodoRepository) -> Router<AppRequestContext> {
    let router = Router(context: AppRequestContext.self)
    router.addMiddleware {
        // logging middleware
        LogRequestsMiddleware(.info)
        //serves the static files in public folder by default. 
        FileMiddleware(searchForIndexHtml: true)
        //example of a middleware that simply middlewares
        Middling()
    }
    let hello_api = HelloAPI()
    do {
        try hello_api.registerHandlers(on: router)
    } catch {
        //LOG THIS
        print("hello api failed to register. Those endpoints will not be available.")
    }
    
    // Add health check endpoint
    router.get("/health") { _, _ -> HTTPResponse.Status in
        //This works because HTTPResponseStatus has been conformed to 
        //ResponseGenerator by hummingbird. A string would also work. 
        return .ok
    }

    //wildcards work: https://docs.hummingbird.codes/2.0/documentation/hummingbird/routerguide#Wildcards
    //this one will only do 1 level only
    //in contrast try ** and `return context.parameters.getCatchAll().joined(separator: "/")` as response. 
    router.get("/files/*") { request, context in
        return request.uri.description
    }

    //https://docs.hummingbird.codes/2.0/documentation/hummingbird/routerguide#Parameter-Capture
    router.get("/user/:id") { request, context in
        guard let id = context.parameters.get("id", as: Int.self) else {
            throw HTTPError(.badRequest)
        }
        return "\(id)"
    }

    router.get("/img/{image}.jpg") { request, context in
        guard let imageName = context.parameters.get("image") else { 
            throw HTTPError(.badRequest)
        }
        return "\(imageName)"
    }

    router.get("/query") { request, context in
        // extract parameter from URL of form /query?id={userId}
        guard let id = request.uri.queryParameters.get("id", as: Int.self) else { 
            throw HTTPError(.badRequest) 
        }
        return "\(id)"
    }


    router.get("tile") { request, context in
        // create `Coordinate` from query parameters in URL of form /tile?x={xCoordinate}&y={yCoordinate}
        guard let position = try? request.uri.decodeQuery(as: Coordinate.self, context: context) else {
            throw HTTPError(.badRequest)
        }
        return position
        //return "\(position.x), \(position.y)"//tiles.get(at: position)
    }

    //curl -i -X POST localhost:8080/tile -d'{"x":12,"y":55}'
    router.post("tile") { request, context -> HTTPResponse.Status in
        let coordinate = try await request.decode(as: Coordinate.self, context: context)
        //do something with the coordinate...
        print("COORDINATE: \(coordinate)")
        //if successful respond...
        return .ok
    }

    // router.group("/clowns")
    router.group("/clowns", context:MyClownContext.self)
        //.put(use: createClown)
        .get(use: {_, _ in "show a list of clowns"})
        .get("{id}", use: {_, context in "show clown with id:\(context.parameters.get("id") ?? "no ID")"})
        // .patch("{id}", editClown)
        // .delete("{id}", deleteClown)


    router.group("/mosaic", context:FlexContext.self)
        .get(use: { request, context in try request.uri.decodeQuery(as: Coordinate.self, context: context) } )
        .post(use: { request, context in try await request.decode(as: Coordinate.self, context: context) } )

    //an elaborate router setup can be hidden inside something with a route collection.
    router.addRoutes(TurnipController().routes, atPath: "turnips")

    //when AppRequestContext == ChannelRequestContext
    router.get("ip") { _, context in
        guard let ip = context.remoteAddress else { throw HTTPError(.badRequest) }
        return "Your IP is \(ip)"
    }

    router.addRoutes(TodoController(repository: repository).endpoints, atPath: "/todos")
    return router
}

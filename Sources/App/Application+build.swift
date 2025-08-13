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
typealias AppRequestContext = BasicRequestContext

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
// func buildRouter(_ repository: some TodoRepository) -> Router<BasicRequestContext> {
//     let router = Router(context: BasicRequestContext.self)
    // Add middleware
    router.addMiddleware {
        // logging middleware
        LogRequestsMiddleware(.info)
        FileMiddleware()
    }
    let hello_api = HelloAPI()
    do {
        try hello_api.registerHandlers(on: router)
    } catch {
        //LOG THIS
        print("hello api failed to register. Those endpoints will not be available.")
    }
    

    // Add health endpoint
    router.get("/health") { _, _ -> HTTPResponse.Status in
        return .ok
    }
    router.addRoutes(TodoController(repository: repository).endpoints, atPath: "/todos")
    return router
}

import Hummingbird
import Foundation //for the JSONDecoder. 

struct FlexDecoder: RequestDecoder {
    func decode<T>(_ type: T.Type, from request: Request, context: some RequestContext) async throws -> T where T : Decodable {
        print("I AM DECODING!!!")
        if let header = request.headers[.contentType] {
            print("found the headers...")
            guard let mediaType = MediaType(from: header) else { throw HTTPError(.badRequest) }
            print("figured out the media type \(mediaType)")
            switch mediaType {
            case .applicationJson:
                print("trying JSON")
                //curl -i -X POST localhost:8080/mosaic -d'{"x":12,"y":55}' -H 'Content-Type: application/json'
                return try await JSONDecoder().decode(type, from: request, context: context)
            case .applicationUrlEncoded:
                print("trying URL")
                //curl -i -X POST 'http://localhost:8080/mosaic' -H 'Content-Type: application/x-www-form-urlencoded' --data-raw 'x=36&y=78'
                return try await URLEncodedFormDecoder().decode(type, from: request, context: context)
            default:
                print("I don't get the type.")
                throw HTTPError(.badRequest, message: "unsupported type")
            }
        } else {
            print("no headers, try query")
            return try request.uri.decodeQuery(as: type, context: context)
        }

    }

}
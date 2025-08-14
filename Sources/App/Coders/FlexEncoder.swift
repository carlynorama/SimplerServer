import Hummingbird
import Foundation

//https://docs.hummingbird.codes/2.0/documentation/hummingbird/responseencoding#Encoding-based-on-Request-headers

struct FlexEncoder: ResponseEncoder {
    func encode(_ value: some Encodable, from request: Request, context: some RequestContext) throws -> Response {
        guard let header = request.headers[values: .accept].first else { throw HTTPError(.badRequest) }
        guard let mediaType = MediaType(from: header) else { throw HTTPError(.badRequest) }
        switch mediaType {
        case .applicationJson:
            return try JSONEncoder().encode(value, from: request, context: context)
        case .applicationUrlEncoded:
            return try URLEncodedFormEncoder().encode(value, from: request, context: context)
        default:
            throw HTTPError(.badRequest)
        }
    }
}
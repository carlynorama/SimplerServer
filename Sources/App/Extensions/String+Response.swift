import Hummingbird

//as stated in https://docs.hummingbird.codes/2.0/documentation/hummingbird/routerguide/
//Conformance of 'String' to protocol 'ResponseGenerator' was already stated in the protocol's module 'Hummingbird'
// but am putting this in the demo project as a reminder as to why it works. 

//String, ByteBuffer, HTTPResponseStatus, Optional have been extended this way. 

// extension String: ResponseGenerator {
//     /// Generate response holding string
//     public func response(from request: Request, context: some RequestContext) -> Response {
//         let buffer = ByteBuffer(string: self)
//         return Response(
//             status: .ok,
//             headers: [.contentType: "text/plain; charset=utf-8"],
//             body: .init(byteBuffer: buffer)
//         )
//     }
// }
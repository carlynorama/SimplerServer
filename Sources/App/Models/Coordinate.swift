import Hummingbird

struct Coordinate: Decodable, ResponseEncodable, Hashable {
    let x: Double
    let y: Double
}
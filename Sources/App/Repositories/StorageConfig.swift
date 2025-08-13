

//TODO: Is there a server config type in hummingbird? 

import Hummingbird

public enum DBConfigError:Error {
    case configCouldNotBeLoaded
    case undefined(String)
}

public struct DBConfig {
    let host: String 
    let port: Int? 
    let user:String 
    let password:String?
    let dbname:String?

    // //TODO: Shouldn't this be a Schema??? 
    // var hostWithPortIfAvailable:String {
    //     if let port {
    //         return "\(hostname):\(port)"
    //     } else {
    //         return hostname
    //     }
    // }
}

extension DBConfig {
    init?(from env:Environment) {
        guard let host = env.get("DBHOST") else {
            return nil
        }
        guard let user = env.get("DBUSER") else {
            return nil
        }
        guard let pass = env.get("DBPASS") else {
            return nil
        }


        self.host = host
        self.user = user
        self.password = pass
        self.dbname = env.get("DBNAME")

        if let portString = env.get("DBPORT") {
            self.port = Int(portString)
        } else {
            self.port = nil
        }
        
    }
}

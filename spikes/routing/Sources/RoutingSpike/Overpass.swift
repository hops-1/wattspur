import Foundation

/// Reads the JSON of an Overpass query for `way[highway]` with its nodes into a bicycle network.
public enum Overpass {
    struct Response: Decodable {
        struct Element: Decodable {
            var type: String
            var id: Int64
            var lat: Double?
            var lon: Double?
            var nodes: [Int64]?
            var tags: [String: String]?
        }
        var elements: [Element]
    }

    public static func bicycleGraph(json: Data) throws -> Graph {
        let elements = try JSONDecoder().decode(Response.self, from: json).elements
        var positions: [Int64: Coordinate] = [:]
        for element in elements where element.type == "node" {
            if let lat = element.lat, let lon = element.lon { positions[element.id] = Coordinate(lat, lon) }
        }
        var graph = Graph()
        var index: [Int64: Int] = [:]
        for way in elements where way.type == "way" {
            guard let tags = way.tags, let rule = bicycle(tags), let ids = way.nodes else { continue }
            var previous: Int?
            for id in ids {
                guard let position = positions[id] else { previous = nil; continue }
                let node = index[id] ?? graph.add(position)
                index[id] = node
                if let previous {
                    let (a, b) = rule.direction < 0 ? (node, previous) : (previous, node)
                    graph.connect(a, b, factor: rule.factor, oneWay: rule.direction != 0)
                }
                previous = node
            }
        }
        return graph
    }

    /// How a bicycle may use a way: the cost factor and the direction (0 both, 1 forward,
    /// −1 backward), or `nil` if not at all. A first guess, not a tuned profile.
    public static func bicycle(_ tags: [String: String]) -> (factor: Double, direction: Int)? {
        let highway = tags["highway"] ?? ""
        let bicycle = tags["bicycle"] ?? ""
        let allowed = ["yes", "designated", "permissive"].contains(bicycle)
        if bicycle == "no" || bicycle == "dismount" || bicycle == "use_sidepath" { return nil }
        if ["no", "private"].contains(tags["access"] ?? ""), !allowed { return nil }
        if tags["motorroad"] == "yes" { return nil }

        var factor: Double
        switch highway {
        case "cycleway": factor = 1
        case "residential", "living_street", "unclassified", "service": factor = 1.15
        case "track": factor = 1.2
        case "path": factor = 1.3
        case "tertiary", "tertiary_link": factor = 1.3
        case "secondary", "secondary_link": factor = 1.8
        case "primary", "primary_link": factor = 2.5
        case "footway", "pedestrian", "bridleway": guard allowed else { return nil }; factor = 1.5
        default: return nil
        }
        if ["track", "lane"].contains(tags["cycleway"] ?? "") || bicycle == "designated" { factor = min(factor, 1.1) }
        switch tags["surface"] ?? "" {
        case "gravel", "dirt", "ground", "unpaved", "cobblestone": factor *= 1.3
        case "sand", "mud", "grass": factor *= 2.5
        default: break
        }
        if ["grade4", "grade5"].contains(tags["tracktype"] ?? "") { factor *= 1.5 }

        var direction = 0
        let oneway = tags["oneway"] ?? (tags["junction"] == "roundabout" ? "yes" : "no")
        if oneway == "yes" { direction = 1 }
        if oneway == "-1" { direction = -1 }
        let against = tags["oneway:bicycle"] == "no"
            || ["cycleway", "cycleway:left", "cycleway:right"].contains { tags[$0]?.hasPrefix("opposite") == true }
        if against { direction = 0 }
        return (factor, direction)
    }
}

import Foundation
import UIKit

// MARK: - Types de stats (fidèles à BitLife)

enum StatType: Int, CaseIterable, Codable {
    case happiness = 0
    case health = 1
    case smarts = 2
    case looks = 3
    case essence = 4
    case fame = 5
    case reputation = 6
    case infamy = 7
    case streetSmarts = 8
    case performance = 9
    case greatness = 10
    case popularity = 11
    case approval = 12
    case charisma = 13
    case respect = 14

    var label: String {
        switch self {
        case .happiness: return "Bonheur"
        case .health: return "Santé"
        case .smarts: return "Intelligence"
        case .looks: return "Beauté"
        case .essence: return "Essence"
        case .fame: return "Notoriété"
        case .reputation: return "Réputation"
        case .infamy: return "Infamie"
        case .streetSmarts: return "Esprit de rue"
        case .performance: return "Performance"
        case .greatness: return "Grandeur"
        case .popularity: return "Popularité"
        case .approval: return "Approbation"
        case .charisma: return "Charisme"
        case .respect: return "Respect"
        }
    }

    var emoji: String {
        switch self {
        case .happiness: return "😊"
        case .health: return "❤️"
        case .smarts: return "🧠"
        case .looks: return "✨"
        case .essence: return "🌌"
        case .fame: return "⭐"
        case .reputation: return "🏅"
        case .infamy: return "😈"
        case .streetSmarts: return "🌍"
        case .performance: return "🎭"
        case .greatness: return "👑"
        case .popularity: return "🌟"
        case .approval: return "👍"
        case .charisma: return "💫"
        case .respect: return "🤝"
        }
    }

    var color: UIColor {
        switch self {
        case .happiness: return UIColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1)
        case .health: return UIColor(red: 0.3, green: 0.85, blue: 0.4, alpha: 1)
        case .smarts: return UIColor(red: 0.3, green: 0.6, blue: 1.0, alpha: 1)
        case .looks: return UIColor(red: 1.0, green: 0.4, blue: 0.7, alpha: 1)
        case .essence: return UIColor(red: 0.7, green: 0.3, blue: 1.0, alpha: 1)
        case .fame: return UIColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 1)
        case .reputation: return UIColor(red: 0.9, green: 0.6, blue: 0.2, alpha: 1)
        case .infamy: return UIColor(red: 0.5, green: 0.2, blue: 0.2, alpha: 1)
        case .streetSmarts: return UIColor(red: 0.4, green: 0.7, blue: 0.5, alpha: 1)
        case .performance: return UIColor(red: 0.9, green: 0.4, blue: 0.6, alpha: 1)
        case .greatness: return UIColor(red: 0.9, green: 0.75, blue: 0.3, alpha: 1)
        case .popularity: return UIColor(red: 1.0, green: 0.5, blue: 0.5, alpha: 1)
        case .approval: return UIColor(red: 0.5, green: 0.8, blue: 0.9, alpha: 1)
        case .charisma: return UIColor(red: 0.9, green: 0.5, blue: 0.9, alpha: 1)
        case .respect: return UIColor(red: 0.6, green: 0.7, blue: 0.8, alpha: 1)
        }
    }
}

// MARK: - Modèles

struct Stats: Codable, Equatable {
    var happiness: Double
    var health: Double
    var smarts: Double
    var looks: Double
    var essence: Double
    var fame: Double
    var reputation: Double
    var infamy: Double
    var streetSmarts: Double
    var performance: Double
    var greatness: Double
    var popularity: Double
    var approval: Double
    var charisma: Double
    var respect: Double

    init() {
        happiness = 50; health = 80; smarts = 50; looks = 50
        essence = 0; fame = 0; reputation = 0; infamy = 0
        streetSmarts = 0; performance = 0; greatness = 0
        popularity = 0; approval = 0; charisma = 0; respect = 0
    }

    init(happiness: Double = 50, health: Double = 80, smarts: Double = 50,
         looks: Double = 50, essence: Double = 0, fame: Double = 0,
         reputation: Double = 0, infamy: Double = 0, streetSmarts: Double = 0,
         performance: Double = 0, greatness: Double = 0, popularity: Double = 0,
         approval: Double = 0, charisma: Double = 0, respect: Double = 0) {
        self.happiness = happiness; self.health = health; self.smarts = smarts
        self.looks = looks; self.essence = essence; self.fame = fame
        self.reputation = reputation; self.infamy = infamy; self.streetSmarts = streetSmarts
        self.performance = performance; self.greatness = greatness; self.popularity = popularity
        self.approval = approval; self.charisma = charisma; self.respect = respect
    }

    func value(for type: StatType) -> Double {
        switch type {
        case .happiness: return happiness
        case .health: return health
        case .smarts: return smarts
        case .looks: return looks
        case .essence: return essence
        case .fame: return fame
        case .reputation: return reputation
        case .infamy: return infamy
        case .streetSmarts: return streetSmarts
        case .performance: return performance
        case .greatness: return greatness
        case .popularity: return popularity
        case .approval: return approval
        case .charisma: return charisma
        case .respect: return respect
        }
    }

    mutating func set(_ value: Double, for type: StatType) {
        switch type {
        case .happiness: happiness = value
        case .health: health = value
        case .smarts: smarts = value
        case .looks: looks = value
        case .essence: essence = value
        case .fame: fame = value
        case .reputation: reputation = value
        case .infamy: infamy = value
        case .streetSmarts: streetSmarts = value
        case .performance: performance = value
        case .greatness: greatness = value
        case .popularity: popularity = value
        case .approval: approval = value
        case .charisma: charisma = value
        case .respect: respect = value
        }
    }

    mutating func add(_ delta: Double, to type: StatType) {
        set(value(for: type) + delta, for: type)
    }

    mutating func clamp() {
        for type in StatType.allCases {
            let v = value(for: type)
            set(max(0, min(100, v)), for: type)
        }
    }

    var isAlive: Bool { health > 0 }
}

struct Job: Codable, Equatable {
    var title: String
    var salary: Double
    var satisfaction: Double
}

struct Relationship: Codable, Equatable {
    var name: String
    var happiness: Double
    var isPartner: Bool
    var isFamily: Bool
}

struct Property: Codable, Equatable {
    var name: String
    var value: Double
}

struct Character: Codable, Equatable {
    var name: String
    var age: Int
    var stats: Stats
    var money: Double
    var job: Job?
    var partnerName: String?
    var children: Int
    var parents: [String]
    var relationships: [Relationship]
    var properties: [Property]
    var lifeLog: [String]
    var isDead: Bool
    var causeOfDeath: String?
    var sex: String
    var sexuality: String
    var educationLevel: Int // 0: école, 1: lycée, 2: université
    var married: Bool
    var healthCondition: String
    var isVampire: Bool
    var isInPrison: Bool
    var prisonYears: Int
    var criminalLevel: Double

    init(name: String = "Le joueur") {
        self.name = name
        self.age = 6
        self.stats = Stats()
        self.money = 100.0
        self.job = nil
        self.partnerName = nil
        self.children = 0
        self.parents = ["Père", "Mère"]
        self.relationships = []
        self.properties = []
        self.lifeLog = ["Tu naquis dans une famille ordinaire."]
        self.isDead = false
        self.causeOfDeath = nil
        self.sex = "Homme"
        self.sexuality = "Hétéro"
        self.educationLevel = 0
        self.married = false
        self.healthCondition = "En bonne santé"
        self.isVampire = false
        self.isInPrison = false
        self.prisonYears = 0
        self.criminalLevel = 0
    }

    var lifeStage: String {
        switch age {
        case 0..<13: return "Enfant"
        case 13..<18: return "Adolescent"
        case 18..<65: return "Adulte"
        default: return "Senior"
        }
    }
}

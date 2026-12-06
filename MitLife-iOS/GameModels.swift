import Foundation
import Combine

// MARK: - Modèles

struct Stat: Codable, Equatable {
    var health: Int
    var happiness: Int
    var intelligence: Int
    var looks: Int
    var strength: Int

    init(health: Int = 80, happiness: Int = 70, intelligence: Int = 50,
         looks: Int = 60, strength: Int = 40) {
        self.health = health
        self.happiness = happiness
        self.intelligence = intelligence
        self.looks = looks
        self.strength = strength
    }

    mutating func clamp() {
        health = max(0, min(100, health))
        happiness = max(0, min(100, happiness))
        intelligence = max(0, min(100, intelligence))
        looks = max(0, min(100, looks))
        strength = max(0, min(100, strength))
    }

    var isAlive: Bool { health > 0 }
}

struct Job: Codable, Equatable {
    var title: String
    var salary: Double
}

struct Relationship: Codable, Equatable {
    var name: String
    var closeness: Int
    var isPartner: Bool
}

struct Character: Codable, Equatable {
    var name: String
    var age: Int
    var stats: Stat
    var money: Double
    var job: Job?
    var partnerName: String?
    var children: Int
    var relationships: [Relationship]
    var lifeLog: [String]
    var isDead: Bool
    var causeOfDeath: String?

    init(name: String = "Le joueur") {
        self.name = name
        self.age = 8
        self.stats = Stat()
        self.money = 500.0
        self.job = nil
        self.partnerName = nil
        self.children = 0
        self.relationships = []
        self.lifeLog = ["Tu naquis dans une famille ordinaire. La vie commence."]
        self.isDead = false
        self.causeOfDeath = nil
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

struct ActivityEffect {
    var health: Int = 0
    var happiness: Int = 0
    var intelligence: Int = 0
    var looks: Int = 0
    var strength: Int = 0
    var money: Double = 0
}

struct Activity: Identifiable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let effect: ActivityEffect
    let minAge: Int
    let requiresJob: Bool
    let condition: (Character) -> Bool

    init(id: String, name: String, description: String, icon: String,
         effect: ActivityEffect, minAge: Int = 0, requiresJob: Bool = false,
         condition: @escaping (Character) -> Bool = { _ in true }) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.effect = effect
        self.minAge = minAge
        self.requiresJob = requiresJob
        self.condition = condition
    }

    func isAvailable(_ c: Character) -> Bool {
        c.age >= minAge && (!requiresJob || c.job != nil) && condition(c)
    }
}

// MARK: - Simulateur de vie

@MainActor
final class LifeSimulator: ObservableObject {
    @Published var character: Character

    let activities: [Activity]
    private let namePool = ["Léo", "Emma", "Hugo", "Lina", "Nathan", "Chloé",
                            "Tom", "Inès", "Adam", "Manon", "Lucas", "Julie"]

    init() {
        self.character = Character()
        self.activities = Self.buildActivities()
    }

    private static func buildActivities() -> [Activity] {
        return [
            Activity(id: "study", name: "Étudier", description: "Grâce à de longs efforts, tu progresses.",
                     icon: "books.vertical",
                     effect: ActivityEffect(health: -3, happiness: -6, intelligence: 7)),
            Activity(id: "read", name: "Lire un livre", description: "Un bon livre fait du bien à l'esprit.",
                     icon: "book",
                     effect: ActivityEffect(happiness: 3, intelligence: 4)),
            Activity(id: "gym", name: "Faire du sport", description: "Le sport renforce le corps.",
                     icon: "figure.run",
                     effect: ActivityEffect(health: -2, happiness: -4, intelligence: 0, looks: 4, strength: 7, money: -10)),
            Activity(id: "sleep", name: "Dormir", description: "Un bon sommeil régénère tout le corps.",
                     icon: "moon.zzz",
                     effect: ActivityEffect(health: 12, happiness: 6)),
            Activity(id: "meditate", name: "Méditer", description: "Tu retrouves l'équilibre intérieur.",
                     icon: "leaf",
                     effect: ActivityEffect(health: 4, happiness: 10)),
            Activity(id: "party", name: "Faire la fête", description: "Une soirée pour décompresser.",
                     icon: "party.popper",
                     effect: ActivityEffect(health: -8, happiness: 14, money: -20)),
            Activity(id: "travel", name: "Voyager", description: "Tu découvres le monde.",
                     icon: "airplane",
                     effect: ActivityEffect(health: -3, happiness: 10, money: -80), minAge: 16),
            Activity(id: "volunteer", name: "Bénévolat", description: "Aider les autres te rend lumineux.",
                     icon: "hand.raised",
                     effect: ActivityEffect(health: -1, happiness: 8, looks: 3), minAge: 14),
            Activity(id: "lookForJob", name: "Chercher un emploi", description: "Tu te lances sur le marché du travail.",
                     icon: "briefcase",
                     effect: ActivityEffect(health: -2, happiness: -3), minAge: 18,
                     condition: { $0.job == nil }),
            Activity(id: "work", name: "Travailler", description: "Le travail rapporte de l'argent.",
                     icon: "bag",
                     effect: ActivityEffect(health: -8, happiness: -5), requiresJob: true),
        ]
    }

    // MARK: Actions

    func perform(activity: Activity) {
        guard !character.isDead, activity.isAvailable(character) else { return }
        let e = activity.effect
        character.stats.health += e.health
        character.stats.happiness += e.happiness
        character.stats.intelligence += e.intelligence
        character.stats.looks += e.looks
        character.stats.strength += e.strength
        character.money += e.money

        if activity.id == "work", let job = character.job {
            character.money += job.salary
            log("Tu travailles et reçois \(Int(job.salary))€ de salaire.")
        }
        if activity.id == "lookForJob" {
            let salary = Double(character.stats.intelligence * 2 + character.stats.looks + 20)
            let titles = ["Stagiaire", "Vendeur", "Comptable", "Développeur",
                          "Infirmier", "Commerçant", "Assistant"]
            character.job = Job(title: titles.randomElement() ?? "Employé", salary: salary)
            log("Tu as trouvé un emploi de \(character.job!.title).")
        }
        if activity.id == "party" && character.age >= 16 && character.partnerName == nil {
            if Int.random(in: 0...3) == 0 {
                character.partnerName = namePool.randomElement()
                log("Tu as rencontré \(character.partnerName!) lors d'une soirée.")
            }
        }

        character.stats.clamp()
        character.money = max(0, character.money)
        log(activityDescription(activity))

        if character.stats.health <= 0 {
            die(cause: "Tu as épuisé ta santé.")
        }
    }

    private func activityDescription(_ a: Activity) -> String {
        return "Tu fais : \(a.name)."
    }

    // MARK: Année suivante

    func nextYear() {
        guard !character.isDead else { return }
        character.age += 1

        if character.age == 65, character.job != nil {
            let pension = character.job!.salary * 12
            character.money += pension
            character.job = nil
            log("Tu prends ta retraite et reçois une pension de \(Int(pension))€.")
        }

        if character.age >= 40 { character.stats.looks -= Int.random(in: 0...3) }
        if character.age >= 60 { character.stats.health -= Int.random(in: 2...5) }
        character.stats.happiness -= Int.random(in: 0...2)
        character.stats.clamp()

        let count = character.age >= 18 ? Int.random(in: 1...2) : 1
        for _ in 0..<count {
            if let event = Self.rollEvent(character, namePool: namePool) {
                event.apply(&character)
            }
        }

        if character.age >= 70 {
            let chance = Double(character.age - 70) * 0.04
            if Double.random(in: 0..<1) < chance {
                die(cause: "Tu meurs de vieillesse, paisiblement.")
                return
            }
        }

        if character.stats.health <= 0 {
            die(cause: "Ta santé a lâché.")
        }
    }

    private func die(cause: String) {
        character.isDead = true
        character.causeOfDeath = cause
        log(cause)
    }

    private func log(_ text: String) {
        character.lifeLog.insert(text, at: 0)
        if character.lifeLog.count > 300 {
            character.lifeLog.removeLast(character.lifeLog.count - 300)
        }
    }

    // MARK: Score de vie

    func lifeScore() -> Int {
        let base = character.age * 10
        let statSum = character.stats.health + character.stats.happiness +
                      character.stats.intelligence + character.stats.looks +
                      character.stats.strength
        let moneyScore = Int(character.money / 10)
        let family = (character.partnerName != nil ? 40 : 0) + character.children * 25
        return base + statSum + moneyScore + family
    }

    func lifeRank() -> String {
        let s = lifeScore()
        switch s {
        case 0..<800: return "Une vie modeste"
        case 800..<1400: return "Une vie correcte"
        case 1400..<2200: return "Une vie réussie"
        case 2200..<3200: return "Une vie épanouie"
        default: return "Une vie légendaire"
        }
    }

    func restart() {
        character = Character(name: character.name)
    }

    // MARK: Événements

    private struct LifeEvent {
        let id: String
        let text: String
        let weight: Int
        let minAge: Int
        let condition: (Character) -> Bool
        let apply: (inout Character) -> Void
    }

    private static func rollEvent(_ c: Character, namePool: [String]) -> LifeEvent? {
        var pool: [LifeEvent] = []

        let events: [LifeEvent] = [
            LifeEvent(id: "exam", text: "Tu as brillamment réussi un examen !", weight: 10, minAge: 10,
                      condition: { _ in true },
                      apply: { $0.stats.intelligence += 5 }),
            LifeEvent(id: "illness", text: "Tu es tombé malade pendant l'année.", weight: 8, minAge: 0,
                      condition: { _ in true },
                      apply: { $0.stats.health -= 10 }),
            LifeEvent(id: "foundMoney", text: "Tu as trouvé 50€ par terre.", weight: 8, minAge: 0,
                      condition: { _ in true },
                      apply: { $0.money += 50 }),
            LifeEvent(id: "lottery", text: "Tu as gagné à la loterie !", weight: 2, minAge: 18,
                      condition: { _ in true },
                      apply: { $0.money += 1000 }),
            LifeEvent(id: "inheritance", text: "Tu as hérité d'une somme d'un proche.", weight: 3, minAge: 25,
                      condition: { _ in true },
                      apply: { $0.money += 600 }),
            LifeEvent(id: "accident", text: "Tu as eu un accident.", weight: 4, minAge: 16,
                      condition: { _ in true },
                      apply: { $0.stats.health -= 15 }),
            LifeEvent(id: "promotion", text: "Tu as obtenu une promotion au travail !", weight: 6, minAge: 20,
                      condition: { $0.job != nil },
                      apply: {
                          if let job = $0.job {
                              let newSalary = min(job.salary * 1.3, 500)
                              $0.job?.salary = newSalary
                              $0.money += newSalary
                          }
                      }),
            LifeEvent(id: "fired", text: "Tu as été licencié.", weight: 3, minAge: 20,
                      condition: { $0.job != nil },
                      apply: { $0.job = nil; $0.stats.happiness -= 10 }),
            LifeEvent(id: "meet", text: "Tu as rencontré une personne charmante.", weight: 7, minAge: 16,
                      condition: { $0.partnerName == nil },
                      apply: {
                          let n = namePool.randomElement() ?? "Quelqu'un"
                          $0.partnerName = n
                          $0.relationships.append(Relationship(name: n, closeness: 50, isPartner: true))
                      }),
            LifeEvent(id: "breakup", text: "Tu as vécu une rupture amoureuse.", weight: 4, minAge: 16,
                      condition: { $0.partnerName != nil },
                      apply: { $0.stats.happiness -= 15; $0.partnerName = nil }),
            LifeEvent(id: "marriage", text: "Tu t'es marié !", weight: 3, minAge: 20,
                      condition: { $0.partnerName != nil && $0.stats.happiness >= 50 },
                      apply: { $0.money -= 100 }),
            LifeEvent(id: "child", text: "Votre famille s'agrandit : un enfant est arrivé !", weight: 3, minAge: 20,
                      condition: { $0.partnerName != nil && $0.children < 5 },
                      apply: { $0.children += 1; $0.money -= 200; $0.stats.happiness += 8 }),
            LifeEvent(id: "friend", text: "Tu t'es fait un nouvel ami.", weight: 6, minAge: 0,
                      condition: { $0.relationships.count < 8 },
                      apply: {
                          let n = namePool.randomElement() ?? "Un ami"
                          $0.relationships.append(Relationship(name: n, closeness: 30, isPartner: false))
                      }),
            LifeEvent(id: "book", text: "Tu as dévoré un livre passionnant.", weight: 6, minAge: 0,
                      condition: { _ in true },
                      apply: { $0.stats.intelligence += 4 }),
            LifeEvent(id: "travelEvt", text: "Un voyage improvisé t'a fait du bien.", weight: 4, minAge: 16,
                      condition: { $0.money >= 100 },
                      apply: { $0.stats.happiness += 10; $0.money -= 80 }),
            LifeEvent(id: "crime", text: "Tu t'es retrouvé dans une mauvaise passe.", weight: 2, minAge: 16,
                      condition: { _ in true },
                      apply: { $0.money -= 200; $0.stats.happiness -= 10 }),
            LifeEvent(id: "jail", text: "Tu as été arrêté pour une erreur de jeunesse.", weight: 1, minAge: 18,
                      condition: { _ in true },
                      apply: { $0.money -= 300; $0.stats.happiness -= 20; $0.stats.health -= 5 }),
            LifeEvent(id: "sport", text: "Tu as progressé régulièrement au sport.", weight: 5, minAge: 14,
                      condition: { _ in true },
                      apply: { $0.stats.strength += 5; $0.stats.looks += 2 }),
            LifeEvent(id: "retireHealth", text: "La vie te pèse un peu plus cette année.", weight: 5, minAge: 60,
                      condition: { _ in true },
                      apply: { $0.stats.happiness -= 6 }),
        ]

        for ev in events {
            if c.age >= ev.minAge && ev.condition(c) {
                pool.append(ev)
            }
        }

        guard !pool.isEmpty else { return nil }
        let total = pool.map { $0.weight }.reduce(0, +)
        var r = Int.random(in: 0...max(1, total - 1))
        for ev in pool {
            r -= ev.weight
            if r < 0 { return ev }
        }
        return pool.last
    }
}

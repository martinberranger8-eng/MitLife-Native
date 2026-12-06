import Foundation
import UIKit

// MARK: - Activités (fidèles à BitLife)

struct Activity: Identifiable {
    let id: String
    let name: String
    let icon: String
    let category: ActivityCategory
    let minAge: Int
    let description: String
    let effect: ActivityEffect
    let requiresJob: Bool
    let requiresEducation: Bool
    let condition: (Character) -> Bool

    init(id: String, name: String, icon: String, category: ActivityCategory,
         minAge: Int = 0, description: String = "",
         effect: ActivityEffect = ActivityEffect(),
         requiresJob: Bool = false, requiresEducation: Bool = false,
         condition: @escaping (Character) -> Bool = { _ in true }) {
        self.id = id
        self.name = name
        self.icon = icon
        self.category = category
        self.description = description
        self.minAge = minAge
        self.effect = effect
        self.requiresJob = requiresJob
        self.requiresEducation = requiresEducation
        self.condition = condition
    }

    func isAvailable(_ c: Character) -> Bool {
        let ageOk = c.age >= minAge
        let jobOk = !requiresJob || c.job != nil
        let eduOk = !requiresEducation || c.educationLevel >= 2
        return ageOk && jobOk && eduOk && !c.isInPrison && condition(c)
    }
}

enum ActivityCategory: String, CaseIterable, Codable {
    case sport = "Sport"
    case mental = "Mental"
    case education = "Éducation"
    case work = "Travail"
    case party = "Fête"
    case travel = "Voyage"
    case medical = "Médical"
    case relationships = "Relations"
    case assets = "Propriétés"
    case crime = "Crime"
    case miniGames = "Mini-jeux"
}

struct ActivityEffect {
    var happiness: Double = 0
    var health: Double = 0
    var smarts: Double = 0
    var looks: Double = 0
    var essence: Double = 0
    var fame: Double = 0
    var reputation: Double = 0
    var infamy: Double = 0
    var streetSmarts: Double = 0
    var performance: Double = 0
    var greatness: Double = 0
    var popularity: Double = 0
    var approval: Double = 0
    var charisma: Double = 0
    var respect: Double = 0
    var money: Double = 0

    init(happiness: Double = 0, health: Double = 0, smarts: Double = 0,
         looks: Double = 0, essence: Double = 0, fame: Double = 0,
         reputation: Double = 0, infamy: Double = 0, streetSmarts: Double = 0,
         performance: Double = 0, greatness: Double = 0, popularity: Double = 0,
         approval: Double = 0, charisma: Double = 0, respect: Double = 0,
         money: Double = 0) {
        self.happiness = happiness
        self.health = health
        self.smarts = smarts
        self.looks = looks
        self.essence = essence
        self.fame = fame
        self.reputation = reputation
        self.infamy = infamy
        self.streetSmarts = streetSmarts
        self.performance = performance
        self.greatness = greatness
        self.popularity = popularity
        self.approval = approval
        self.charisma = charisma
        self.respect = respect
        self.money = money
    }
}

// MARK: - Simulateur de vie

final class LifeSimulator {
    var character: Character
    let activities: [Activity]

    private let namePool = ["Léo", "Emma", "Hugo", "Lina", "Nathan", "Chloé",
                            "Tom", "Inès", "Adam", "Manon", "Lucas", "Julie",
                            "Sarah", "Michel", "Paul", "Céline", "David", "Lucie"]
    private let jobs = ["Stagiaire", "Vendeur", "Comptable", "Développeur",
                        "Infirmier", "Commerçant", "Assistant", "Professeur",
                        "Médecin", "Avocat", "Policier", "Boucher",
                        "Plombier", "Électricien", "Journaliste", "Architecte"]
    private let properties = ["Appartement", "Maison", "Villa", "Manoir",
                              "Camping-car", "Voiture", "Lutte", "Boîte de nuit"]
    private let schools = ["École primaire", "Collège", "Lycée", "Université"]

    init() {
        self.character = Character()
        self.activities = Self.buildActivities()
    }

    private static func buildActivities() -> [Activity] {
        return [
            // MARK: Sport
            Activity(id: "sport", name: "Sport", icon: "🏃", category: .sport,
                     description: "Fais du sport pour améliorer ta santé et ta force.",
                     effect: ActivityEffect(happiness: -5, health: 12, looks: 4, streetSmarts: 6, money: -5)),
            Activity(id: "gym", name: "Gym", icon: "🏋️", category: .sport, minAge: 13,
                     description: "Travaille ta condition physique.",
                     effect: ActivityEffect(happiness: -3, health: 8, looks: 5, money: -10)),
            Activity(id: "coach", name: "Coach sportif", icon: "📐", category: .sport, minAge: 18,
                     description: "Entraînement avec un coach.",
                     effect: ActivityEffect(happiness: -8, health: 15, looks: 6, money: -40)),

            // MARK: Mental
            Activity(id: "meditate", name: "Méditation", icon: "🧘", category: .mental,
                     description: "Apaise ton esprit et améliore ton bonheur.",
                     effect: ActivityEffect(happiness: 15, health: 5, essence: 3)),
            Activity(id: "read", name: "Lecture", icon: "📖", category: .mental,
                     description: "Développe ton intelligence.",
                     effect: ActivityEffect(happiness: 3, smarts: 8, essence: 1)),
            Activity(id: "study", name: "Études", icon: "📚", category: .mental,
                     description: "Travaille tes connaissances.",
                     effect: ActivityEffect(happiness: -8, health: -3, smarts: 12, money: -5)),

            // MARK: Éducation
            Activity(id: "school", name: "École", icon: "🏫", category: .education,
                     description: "Vais à l'école.",
                     effect: ActivityEffect(happiness: -5, health: -2, smarts: 8)),
            Activity(id: "university", name: "Université", icon: "🎓", category: .education, minAge: 18,
                     description: "Poursuis des études supérieures.",
                     effect: ActivityEffect(happiness: -10, health: -5, smarts: 15, money: -100)),

            // MARK: Travail
            Activity(id: "lookForJob", name: "Chercher un travail", icon: "💼", category: .work, minAge: 16,
                     description: "Trouve un emploi.",
                     condition: { $0.job == nil }),
            Activity(id: "work", name: "Travailler", icon: "🛠️", category: .work,
                     description: "Gangne de l'argent au travail.",
                     effect: ActivityEffect(happiness: -8, health: -5),
                     requiresJob: true),
            Activity(id: "raise", name: "Demander une augmentation", icon: "📈", category: .work, minAge: 20,
                     description: "Demande une augmentation de salaire.",
                     effect: ActivityEffect(happiness: -3, charisma: 2),
                     requiresJob: true),
            Activity(id: "quitJob", name: "Quitter son travail", icon: "🚪", category: .work,
                     description: "Lâche ton emploi.",
                     effect: ActivityEffect(happiness: 5),
                     requiresJob: true),

            // MARK: Fête
            Activity(id: "party", name: "Fête", icon: "🎉", category: .party, minAge: 13,
                     description: "Fais la fête pour te détendre.",
                     effect: ActivityEffect(happiness: 20, health: -10, popularity: 5, money: -20)),
            Activity(id: "bar", name: "Bar", icon: "🍺", category: .party, minAge: 18,
                     description: "Bois un verre au bar.",
                     effect: ActivityEffect(happiness: 12, health: -6, charisma: 2, money: -15)),

            // MARK: Voyage
            Activity(id: "travel", name: "Voyage", icon: "✈️", category: .travel, minAge: 12,
                     description: "Voyage pour te changer les idées.",
                     effect: ActivityEffect(happiness: 18, health: -3, charisma: 3, money: -100)),

            // MARK: Médical
            Activity(id: "doctor", name: "Médecin", icon: "🏥", category: .medical,
                     description: "Consulte un médecin.",
                     effect: ActivityEffect(happiness: -3, health: 25, money: -50)),
            Activity(id: "dentist", name: "Dentiste", icon: "🦷", category: .medical,
                     description: "Soigne tes dents.",
                     effect: ActivityEffect(happiness: -2, health: 15, money: -40)),

            // MARK: Relations
            Activity(id: "family", name: "Famille", icon: "👨‍👩‍👧", category: .relationships,
                     description: "Passe du temps avec ta famille.",
                     effect: ActivityEffect(happiness: 10, charisma: 2)),
            Activity(id: "friends", name: "Amis", icon: "👥", category: .relationships,
                     description: "Vois tes amis.",
                     effect: ActivityEffect(happiness: 12, popularity: 4, charisma: 2, money: -10)),
            Activity(id: "date", name: "Rencontre", icon: "❤️", category: .relationships, minAge: 16,
                     description: "Sort avec quelqu'un.",
                     effect: ActivityEffect(happiness: 15, charisma: 3, money: -20),
                     condition: { $0.partnerName == nil }),

            // MARK: Propriétés
            Activity(id: "buyHouse", name: "Acheter une maison", icon: "🏠", category: .assets, minAge: 18,
                     description: "Acquiert un bien immobilier.",
                     effect: ActivityEffect(happiness: 10, money: -20000),
                     condition: { $0.money >= 20000 }),
            Activity(id: "buyCar", name: "Acheter une voiture", icon: "🚗", category: .assets, minAge: 16,
                     description: "Achète une voiture.",
                     effect: ActivityEffect(happiness: 8, looks: 2, money: -5000),
                     condition: { $0.money >= 5000 }),

            // MARK: Crime
            Activity(id: "steal", name: "Voler", icon: "🎭", category: .crime, minAge: 16,
                     description: "Voles quelque chose (risqué).",
                     effect: ActivityEffect(happiness: -5, reputation: -10, infamy: 15, streetSmarts: 3, money: 200)),
            Activity(id: "rob", name: "Attaquer", icon: "👊", category: .crime, minAge: 18,
                     description: "Attaque quelqu'un (très risqué).",
                     effect: ActivityEffect(health: -15, infamy: 30, streetSmarts: 5, money: 500)),
        ]
    }

    // MARK: Actions

    func perform(activity: Activity) {
        guard !character.isDead, !character.isInPrison, activity.isAvailable(character) else { return }

        // Appliquer les effets
        let e = activity.effect
        character.stats.happiness += e.happiness
        character.stats.health += e.health
        character.stats.smarts += e.smarts
        character.stats.looks += e.looks
        character.stats.essence += e.essence
        character.stats.fame += e.fame
        character.stats.reputation += e.reputation
        character.stats.infamy += e.infamy
        character.stats.streetSmarts += e.streetSmarts
        character.stats.performance += e.performance
        character.stats.greatness += e.greatness
        character.stats.popularity += e.popularity
        character.stats.approval += e.approval
        character.stats.charisma += e.charisma
        character.stats.respect += e.respect
        character.money += e.money

        // Travail
        if activity.id == "work", var job = character.job {
            character.money += job.salary
            job.satisfaction -= 2
            character.job = job
            log("Tu travailles et reçois \(Int(job.salary))€.")
        }

        // Chercher un travail
        if activity.id == "lookForJob" {
            let salary = Double(character.stats.smarts * 3 + character.stats.charisma * 2 + character.stats.looks + 20)
            character.job = Job(title: jobs.randomElement() ?? "Employé",
                                salary: max(50, salary),
                                satisfaction: 50)
            log("Tu as trouvé un emploi de \(character.job!.title).")
        }

        // Augmentation
        if activity.id == "raise", var job = character.job {
            if Double.random(in: 0..<0.5) < 0.5 {
                job.salary *= 1.2
                character.job = job
                log("Tu obtiens une augmentation ! Salaire passé à \(Int(job.salary))€.")
            } else {
                log("Ta demande d'augmentation a été refusée.")
                character.stats.happiness -= 5
            }
        }

        // Retraite
        if activity.id == "quitJob" {
            character.job = nil
            log("Tu as quitté ton emploi.")
        }

        // Rencontre
        if activity.id == "date" && character.partnerName == nil {
            if Double.random(in: 0..<1) < 0.6 {
                character.partnerName = namePool.randomElement()
                character.relationships.append(Relationship(name: character.partnerName!, happiness: 60, isPartner: true, isFamily: false))
                log("Tu commences une relation avec \(character.partnerName!).")
            } else {
                log("La rencontre n'a rien donné.")
            }
        }

        // Achat maison
        if activity.id == "buyHouse" {
            character.properties.append(Property(name: "Maison", value: 20000))
            log("Tu as acheté une maison pour 20 000€.")
        }

        // Achat voiture
        if activity.id == "buyCar" {
            character.properties.append(Property(name: "Voiture", value: 5000))
            log("Tu as acheté une voiture pour 5 000€.")
        }

        // Crime - risque de prison
        if activity.id == "steal" || activity.id == "rob" {
            let detectionChance = 0.2 + (activity.id == "rob" ? 0.3 : 0.1)
            if Double.random(in: 0..<1) < detectionChance {
                log("Tu as été arrêté pour tes actes !")
                enterPrison()
            }
        }

        // Éducation
        if activity.id == "school" && character.age < 18 {
            character.educationLevel = min(character.educationLevel + 1, 2)
        }
        if activity.id == "university" && character.educationLevel >= 2 {
            character.stats.smarts += 5
        }

        character.stats.clamp()
        character.money = max(0, character.money)

        // Événement de vie aléatoire après une activité
        if Double.random(in: 0..<1) < 0.12 {
            rollLifeEvent()
        }

        // Décès par santé
        if character.stats.health <= 0 {
            die(cause: "Ta santé a lâché.")
        }
    }

    // MARK: Année suivante

    func nextYear() {
        guard !character.isDead else { return }
        character.age += 1

        // Prison
        if character.isInPrison {
            character.prisonYears -= 1
            if character.prisonYears <= 0 {
                log("Tu sors de prison.")
                character.isInPrison = false
                character.prisonYears = 0
                character.stats.infamy = max(0, character.stats.infamy - 20)
            } else {
                character.stats.happiness -= 10
                character.stats.health -= 5
                character.stats.smarts += 2
                log("Tu es en prison (\(character.prisonYears) an(s) restante(s)).")
                if character.stats.health <= 0 { die(cause: "Tu meurs en prison."); return }
                return
            }
        }

        // Retraite
        if character.age == 65, character.job != nil {
            let pension = character.job!.salary * 12
            character.money += pension
            character.job = nil
            log("Tu prends ta retraite. Pension de \(Int(pension))€.")
        }

        // Éducation automatique
        if character.age == 6 { character.educationLevel = 0 }
        if character.age == 12 { character.educationLevel = 1; log("Tu entres au collège.") }
        if character.age == 16 { character.educationLevel = 2; log("Tu entres au lycée.") }
        if character.age == 18 && character.educationLevel == 2 {
            log("Tu obtiens ton diplôme. Tu peux travailler ou étudier à l'université.")
        }

        // Vieillissement
        if character.age >= 40 { character.stats.looks -= Double(Int.random(in: 0...3)) }
        if character.age >= 55 { character.stats.health -= Double(Int.random(in: 2...5)) }
        if character.age >= 65 { character.stats.health -= Double(Int.random(in: 4...8)) }
        character.stats.happiness -= Double(Int.random(in: 0...2))
        character.stats.clamp()

        // Événements aléatoires (1-3 par an)
        let count = character.age >= 18 ? Int.random(in: 1...3) : 1
        for _ in 0..<count {
            rollLifeEvent()
        }

        // Décès par vieillesse
        if character.age >= 70 {
            let chance = Double(character.age - 70) * 0.035
            if Double.random(in: 0..<1) < chance {
                die(cause: "Tu meurs de vieillesse, paisiblement.")
                return
            }
        }

        // Décès par santé
        if character.stats.health <= 0 {
            die(cause: "Ta santé a lâché.")
        }
    }

    private func enterPrison() {
        character.isInPrison = true
        character.prisonYears = Int.random(in: 1...5)
        log("Tu es condamné à \(character.prisonYears) an(s) de prison.")
    }

    private func die(cause: String) {
        character.isDead = true
        character.causeOfDeath = cause
        log(cause)
    }

    private func log(_ text: String) {
        character.lifeLog.insert(text, at: 0)
        if character.lifeLog.count > 500 {
            character.lifeLog.removeLast(character.lifeLog.count - 500)
        }
    }

    // MARK: Événements de vie

    private func rollLifeEvent() {
        let events: [LifeEvent] = [
            LifeEvent(id: "exam", text: "Tu passes un examen avec succès !", weight: 10, minAge: 10,
                      apply: { $0.stats.smarts += 5 }),
            LifeEvent(id: "illness", text: "Tu es tombé malade.", weight: 8,
                      apply: { $0.stats.health -= 15 }),
            LifeEvent(id: "foundMoney", text: "Tu as trouvé 100€ par terre.", weight: 7,
                      apply: { $0.money += 100 }),
            LifeEvent(id: "lottery", text: "Tu as gagné à la loterie !", weight: 2, minAge: 18,
                      apply: { $0.money += 2000 }),
            LifeEvent(id: "inheritance", text: "Tu as hérité d'une somme d'un proche.", weight: 3, minAge: 20,
                      apply: { $0.money += 3000 }),
            LifeEvent(id: "accident", text: "Tu as eu un accident.", weight: 4, minAge: 12,
                      apply: { $0.stats.health -= 20 }),
            LifeEvent(id: "promotion", text: "Tu obtiens une promotion !", weight: 5, minAge: 20,
                      condition: { $0.job != nil },
                      apply: { if var j = $0.job { j.salary *= 1.3; $0.money += j.salary; $0.job = j } }),
            LifeEvent(id: "fired", text: "Tu as été licencié.", weight: 3, minAge: 20,
                      condition: { $0.job != nil },
                      apply: { $0.job = nil; $0.stats.happiness -= 15 }),
            LifeEvent(id: "meet", text: "Tu rencontres une personne charmante.", weight: 7, minAge: 16,
                      condition: { $0.partnerName == nil },
                      apply: {
                          let n = self.namePool.randomElement() ?? "Quelqu'un"
                          $0.partnerName = n
                          $0.relationships.append(Relationship(name: n, happiness: 50, isPartner: true, isFamily: false))
                      }),
            LifeEvent(id: "breakup", text: "Tu vis une rupture amoureuse.", weight: 4, minAge: 16,
                      condition: { $0.partnerName != nil },
                      apply: { $0.stats.happiness -= 20; $0.partnerName = nil }),
            LifeEvent(id: "marriage", text: "Tu te maries !", weight: 3, minAge: 20,
                      condition: { $0.partnerName != nil && $0.stats.happiness >= 50 },
                      apply: { $0.married = true; $0.money -= 500; $0.stats.happiness += 10 }),
            LifeEvent(id: "child", text: "Votre famille s'agrandit !", weight: 3, minAge: 20,
                      condition: { $0.partnerName != nil && $0.children < 6 },
                      apply: { $0.children += 1; $0.money -= 500; $0.stats.happiness += 12 }),
            LifeEvent(id: "friend", text: "Tu te fais un nouvel ami.", weight: 6,
                      apply: {
                          let n = self.namePool.randomElement() ?? "Un ami"
                          $0.relationships.append(Relationship(name: n, happiness: 30, isPartner: false, isFamily: false))
                      }),
            LifeEvent(id: "book", text: "Tu dévore un livre passionnant.", weight: 6,
                      apply: { $0.stats.smarts += 4 }),
            LifeEvent(id: "travelEvt", text: "Un voyage imprévu te fait du bien.", weight: 4, minAge: 12,
                      condition: { $0.money >= 200 },
                      apply: { $0.stats.happiness += 15; $0.money -= 150 }),
            LifeEvent(id: "crime", text: "Tu te retrouves dans une mauvaise passe.", weight: 2, minAge: 16,
                      apply: { $0.money -= 500; $0.stats.happiness -= 10; $0.stats.infamy += 10 }),
            LifeEvent(id: "jail", text: "Tu es arrêté.", weight: 2, minAge: 18,
                      condition: { $0.stats.infamy >= 30 },
                      apply: { $0.money -= 500; $0.stats.happiness -= 25; self.enterPrisonHelper(&$0) }),
            LifeEvent(id: "sport", text: "Tu progresses au sport.", weight: 5, minAge: 10,
                      apply: { $0.stats.health += 5; $0.stats.looks += 3 }),
            LifeEvent(id: "fame", text: "Tu deviens connu !", weight: 2, minAge: 18,
                      apply: { $0.stats.fame += 15; $0.stats.popularity += 10 }),
            LifeEvent(id: "inspiration", text: "Tu es inspiré par une idée géniale.", weight: 4, minAge: 16,
                      apply: { $0.stats.greatness += 5; $0.stats.smarts += 3 }),
            LifeEvent(id: "oldAge", text: "La vie te pèse un peu plus cette année.", weight: 5, minAge: 55,
                      apply: { $0.stats.happiness -= 8; $0.stats.health -= 5 }),
            LifeEvent(id: "inheritance2", text: "Un parent te laisse un héritage.", weight: 2, minAge: 30,
                      condition: { $0.age >= 30 },
                      apply: { $0.money += 5000 }),
        ]

        var pool: [LifeEvent] = []
        for ev in events {
            if character.age >= ev.minAge && (ev.condition == nil || ev.condition!(character)) {
                pool.append(ev)
            }
        }

        guard !pool.isEmpty else { return }
        let total = pool.map { $0.weight }.reduce(0, +)
        var r = Int.random(in: 0...max(1, total - 1))
        for ev in pool {
            r -= ev.weight
            if r < 0 {
                ev.apply(&character)
                character.stats.clamp()
                character.money = max(0, character.money)
                log(ev.text)
                return
            }
        }
    }

    private func enterPrisonHelper(_ c: inout Character) {
        c.isInPrison = true
        c.prisonYears = Int.random(in: 1...4)
    }

    private struct LifeEvent {
        let id: String
        let text: String
        let weight: Int
        let minAge: Int
        let condition: ((Character) -> Bool)?
        let apply: (inout Character) -> Void

        init(id: String, text: String, weight: Int, minAge: Int = 0,
             condition: ((Character) -> Bool)? = nil,
             apply: @escaping (inout Character) -> Void) {
            self.id = id
            self.text = text
            self.weight = weight
            self.minAge = minAge
            self.condition = condition
            self.apply = apply
        }
    }

    // MARK: Score

    func lifeScore() -> Int {
        let base = character.age * 10
        let statSum = character.stats.happiness + character.stats.health +
                      character.stats.smarts + character.stats.looks +
                      character.stats.fame + character.stats.reputation +
                      character.stats.charisma + character.stats.greatness
        let moneyScore = Int(character.money / 10)
        let family = (character.married ? 60 : 0) + character.children * 30
        let propertyVal = character.properties.reduce(0) { $0 + $1.value } / 100
        return base + Int(statSum) + moneyScore + family + Int(propertyVal)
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
}

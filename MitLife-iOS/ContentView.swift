import SwiftUI

struct ContentView: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        if sim.character.isDead {
            GameOverView()
        } else {
            GameView()
        }
    }
}

// MARK: - Vue principale

struct GameView: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Casier d'identité
                    IdentityCard()

                    // Statistiques
                    StatsCard()

                    // Actions
                    ActionsCard()

                    // Bouton "Année suivante"
                    Button(action: { sim.nextYear() }) {
                        Label("Avancer d'un an", systemImage: "clock.arrow.2.circlepath")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    // Journal
                    JournalCard()
                }
                .padding()
            }
            .navigationTitle("MitLife")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Carte identité

struct IdentityCard: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(.blue)

            Text(sim.character.name)
                .font(.title.bold())

            Text("\(sim.character.age) ans · \(sim.character.lifeStage)")
                .font(.subheadline)
                .foregroundColor(.secondary)

            if let job = sim.character.job {
                Label(job.title, systemImage: "briefcase")
                    .font(.subheadline)
            } else {
                Label("Sans emploi", systemImage: "briefcase.slash")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 16) {
                if let partner = sim.character.partnerName {
                    Label(partner, systemImage: "heart")
                }
                if sim.character.children > 0 {
                    Label("\(sim.character.children) enfant(s)", systemImage: "person.2")
                }
            }
        }
        .cardStyle()
    }
}

// MARK: - Carte statistiques

struct StatsCard: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Statuts")
                .font(.headline)
            statBar(label: "Santé", value: sim.character.stats.health, color: .green)
            statBar(label: "Bonheur", value: sim.character.stats.happiness, color: .yellow)
            statBar(label: "Intelligence", value: sim.character.stats.intelligence, color: .blue)
            statBar(label: "Beauté", value: sim.character.stats.looks, color: .pink)
            statBar(label: "Force", value: sim.character.stats.strength, color: .purple)

            HStack {
                Spacer()
                Label("\(Int(sim.character.money))€", systemImage: "euro.circle.fill")
                    .font(.title2.bold())
                    .foregroundColor(.green)
            }
            .padding(.top, 4)
        }
        .cardStyle()
    }

    private func statBar(label: String, value: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label).font(.caption)
                Spacer()
                Text("\(value)").font(.caption.bold())
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: max(0, geo.size.width * CGFloat(value) / 100), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Carte actions

struct ActionsCard: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Activités")
                .font(.headline)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2), spacing: 10) {
                ForEach(sim.activities) { activity in
                    ActivityButton(activity: activity)
                }
            }
        }
        .cardStyle()
    }
}

struct ActivityButton: View {
    @EnvironmentObject var sim: LifeSimulator
    let activity: Activity

    var body: some View {
        Button(action: { sim.perform(activity: activity) }) {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: activity.icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                Text(activity.name)
                    .font(.caption.bold())
                Text(activity.description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 90, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(10)
        }
        .disabled(!activity.isAvailable(sim.character))
        .opacity(activity.isAvailable(sim.character) ? 1 : 0.4)
    }
}

// MARK: - Carte journal

struct JournalCard: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Journal")
                .font(.headline)
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(sim.character.lifeLog.prefix(30).enumerated()), id: \.offset) { _, entry in
                        Text("• \(entry)")
                            .font(.subheadline)
                    }
                }
            }
            .frame(maxHeight: 180)
        }
        .cardStyle()
    }
}

// MARK: - Fin de vie

struct GameOverView: View {
    @EnvironmentObject var sim: LifeSimulator

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)

                Text("Fin de vie")
                    .font(.title.bold())

                if let cause = sim.character.causeOfDeath {
                    Text("Cause du décès : \(cause)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 8) {
                    Text("\(sim.character.age) ans")
                        .font(.largeTitle.bold())
                    Text("Score de vie : \(sim.lifeScore())")
                        .font(.headline)
                    Text(sim.lifeRank())
                        .font(.title2.bold())
                        .foregroundColor(.blue)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                Button(action: { sim.restart() }) {
                    Label("Recommencer", systemImage: "arrow.clockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
    }
}

// MARK: - Style

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
    }
}

#Preview {
    ContentView().environmentObject(LifeSimulator())
}

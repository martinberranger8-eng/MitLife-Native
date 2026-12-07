import UIKit

// MARK: - Stats détaillées

class StatsDetailViewController: UIViewController {
    private let sim: LifeSimulator

    init(sim: LifeSimulator) {
        self.sim = sim
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.06, blue: 0.12, alpha: 1)
        title = "Statistiques"
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(dismissSelf))

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        let header = makeLabel("TOUS LES STATS", size: 12, weight: .bold)
        header.textColor = UIColor(white: 0.5, alpha: 1)
        stack.addArrangedSubview(header)

        for stat in StatType.allCases {
            stack.addArrangedSubview(statRow(stat))
        }

        // Résumé
        let summaryCard = UIView()
        summaryCard.backgroundColor = UIColor(red: 0.12, green: 0.1, blue: 0.18, alpha: 1)
        summaryCard.layer.cornerRadius = 12
        summaryCard.translatesAutoresizingMaskIntoConstraints = false
        let summaryStack = UIStackView()
        summaryStack.axis = .vertical
        summaryStack.spacing = 6
        summaryStack.translatesAutoresizingMaskIntoConstraints = false

        let c = sim.character
        let moneyL = makeLabel("💰 Argent : €\(Int(c.money))", size: 14, weight: .bold)
        moneyL.textColor = UIColor(red: 0.3, green: 0.75, blue: 0.35, alpha: 1)
        let scoreL = makeLabel("⭐ Score : \(sim.lifeScore())", size: 14, weight: .bold)
        scoreL.textColor = UIColor(red: 0.5, green: 0.6, blue: 0.9, alpha: 1)
        let rankL = makeLabel(sim.lifeRank(), size: 13)
        summaryStack.addArrangedSubview(moneyL)
        summaryStack.addArrangedSubview(scoreL)
        summaryStack.addArrangedSubview(rankL)

        summaryCard.addSubview(summaryStack)
        constrainFill(summaryStack, summaryCard)
        stack.addArrangedSubview(summaryCard)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -14),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -14),
        ])
    }

    private func statRow(_ type: StatType) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(red: 0.12, green: 0.1, blue: 0.18, alpha: 1)
        container.layer.cornerRadius = 10
        container.translatesAutoresizingMaskIntoConstraints = false

        let value = sim.character.stats.value(for: type)
        let topStack = UIStackView()
        topStack.axis = .horizontal
        topStack.spacing = 8
        let label = UILabel()
        label.text = type.emoji + " " + type.label
        label.font = .systemFont(ofSize: 13)
        label.textColor = .white
        let val = UILabel()
        val.text = "\(Int(value))"
        val.font = .systemFont(ofSize: 13, weight: .bold)
        val.textAlignment = .right
        val.textColor = UIColor(white: 0.8, alpha: 1)
        topStack.addArrangedSubview(label)
        topStack.addArrangedSubview(val)
        container.addSubview(topStack)

        let track = UIView()
        track.backgroundColor = UIColor(white: 0.15, alpha: 0.7)
        track.layer.cornerRadius = 6
        track.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(track)
        let fill = UIView()
        fill.backgroundColor = type.color
        fill.layer.cornerRadius = 6
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            track.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 6),
            track.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            track.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            track.heightAnchor.constraint(equalToConstant: 12),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: CGFloat(max(0, min(100, value))) / 100.0),
        ])
        return container
    }

    @objc private func dismissSelf() { dismiss(animated: true) }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: size, weight: weight)
        l.textColor = .white
        return l
    }

    private func constrainFill(_ view: UIView, _ container: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
        ])
    }
}

// MARK: - Journal

class JournalViewController: UIViewController {
    private let sim: LifeSimulator

    init(sim: LifeSimulator) {
        self.sim = sim
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.06, blue: 0.12, alpha: 1)
        title = "Journal de vie"
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(dismissSelf))

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        for entry in sim.character.lifeLog {
            let card = UIView()
            card.backgroundColor = UIColor(red: 0.12, green: 0.1, blue: 0.18, alpha: 1)
            card.layer.cornerRadius = 10
            card.translatesAutoresizingMaskIntoConstraints = false
            let label = UILabel()
            label.text = "• \(entry)"
            label.font = .systemFont(ofSize: 14)
            label.textColor = .white
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(label)
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
                label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
                label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
                label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            ])
            stack.addArrangedSubview(card)
        }

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -14),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -14),
        ])
    }

    @objc private func dismissSelf() { dismiss(animated: true) }
}

// MARK: - Création de personnage (God Mode)

class CreateCharacterViewController: UIViewController {
    private var nameInput: UITextField!
    private var sliders: [StatType: UISlider] = [:]
    private var sim: LifeSimulator!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.06, blue: 0.12, alpha: 1)
        title = "Créer un personnage"

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        // Nom
        let nameCard = makeCard()
        let nameStack = UIStackView()
        nameStack.axis = .vertical
        nameStack.spacing = 8
        nameStack.translatesAutoresizingMaskIntoConstraints = false
        let nameLabel = makeLabel("Nom du personnage", size: 13, weight: .bold)
        nameInput = UITextField()
        nameInput.placeholder = "Le joueur"
        nameInput.borderStyle = .roundedRect
        nameInput.backgroundColor = UIColor(red: 0.18, green: 0.15, blue: 0.26, alpha: 1)
        nameInput.textColor = .white
        nameInput.translatesAutoresizingMaskIntoConstraints = false
        nameStack.addArrangedSubview(nameLabel)
        nameStack.addArrangedSubview(nameInput)
        nameCard.addSubview(nameStack)
        constrainFill(nameStack, nameCard)
        stack.addArrangedSubview(nameCard)

        // Sexe
        let sexCard = makeCard()
        let sexStack = UIStackView()
        sexStack.axis = .horizontal
        sexStack.spacing = 8
        sexStack.distribution = .fillEqually
        sexStack.translatesAutoresizingMaskIntoConstraints = false
        let maleBtn = makeButton("👦 Homme", color: UIColor(red: 0.2, green: 0.3, blue: 0.55, alpha: 1))
        let femaleBtn = makeButton("👧 Femme", color: UIColor(red: 0.5, green: 0.2, blue: 0.5, alpha: 1))
        sexStack.addArrangedSubview(maleBtn)
        sexStack.addArrangedSubview(femaleBtn)
        sexCard.addSubview(sexStack)
        constrainFill(sexStack, sexCard)
        stack.addArrangedSubview(sexCard)

        // Sliders des stats
        let statsCard = makeCard()
        let statsStack = UIStackView()
        statsStack.axis = .vertical
        statsStack.spacing = 10
        statsStack.translatesAutoresizingMaskIntoConstraints = false

        let mainStats: [StatType] = [.happiness, .health, .smarts, .looks]
        for stat in mainStats {
            statsStack.addArrangedSubview(sliderRow(stat, defaultValue: 50))
        }
        statsCard.addSubview(statsStack)
        constrainFill(statsStack, statsCard)
        stack.addArrangedSubview(statsCard)

        // Bouton commencer
        let startBtn = makeButton(" COMMENCER LA VIE ", color: UIColor(red: 0.2, green: 0.3, blue: 0.55, alpha: 1)) { [weak self] in
            self?.startLife()
        }
        stack.addArrangedSubview(startBtn)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -16),
        ])
    }

    private func sliderRow(_ type: StatType, defaultValue: Double) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        let topStack = UIStackView()
        topStack.axis = .horizontal
        topStack.spacing = 8
        let label = makeLabel(type.emoji + " " + type.label, size: 13, weight: .semibold)
        let valLabel = UILabel()
        valLabel.text = "\(Int(defaultValue))"
        valLabel.font = .systemFont(ofSize: 13, weight: .bold)
        valLabel.textAlignment = .right
        valLabel.textColor = type.color
        topStack.addArrangedSubview(label)
        topStack.addArrangedSubview(valLabel)
        container.addSubview(topStack)

        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 100
        slider.value = Float(defaultValue)
        slider.tintColor = type.color
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(sliderChanged(_:)), for: .valueChanged)
        sliders[type] = slider
        slider.tag = type.rawValue
        valLabel.tag = 1000 + type.rawValue
        container.addSubview(slider)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: container.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            slider.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 6),
            slider.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            slider.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
        return container
    }

    @objc private func sliderChanged(_ slider: UISlider) {
        let statType = StatType(rawValue: slider.tag)
        let valLabel = view.viewWithTag(1000 + slider.tag) as? UILabel
        if let stat = statType, let label = valLabel {
            label.text = "\(Int(slider.value))"
        }
    }

    private func startLife() {
        let name = nameInput.text?.trimmingCharacters(in: .whitespaces) ?? "Le joueur"
        let char = Character(name: name)
        char.stats = Stats(happiness: sliders[.happiness]?.value ?? 50,
                          health: sliders[.health]?.value ?? 80,
                          smarts: sliders[.smarts]?.value ?? 50,
                          looks: sliders[.looks]?.value ?? 50)
        char.lifeLog = ["Tu naquis dans une famille ordinaire. La vie commence."]
        sim = LifeSimulator()
        sim.character = char
        sim.character.lifeLog = char.lifeLog

        let mainVC = MainViewController(sim: sim)
        if let win = view.window {
            win.rootViewController = UINavigationController(rootViewController: mainVC)
        }
    }

    private func makeCard() -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.12, green: 0.1, blue: 0.18, alpha: 1)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: size, weight: weight)
        l.textColor = .white
        return l
    }

    private func makeButton(_ title: String, color: UIColor, action: @escaping () -> Void) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.contentInsets = NSDirectionalEdgeInsets(top: 13, leading: 20, bottom: 13, trailing: 20)
        config.background.backgroundColor = color
        config.background.cornerRadius = 12
        btn.configuration = config
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        btn.addAction(UIAction { _ in action() }, for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    private func constrainFill(_ view: UIView, _ container: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
        ])
    }
}

import UIKit

class ViewController: UIViewController {
    private var sim = LifeSimulator()
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var stack: UIStackView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.09, green: 0.07, blue: 0.16, alpha: 1)
        setupUI()
        refresh()
    }

    private func setupUI() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
        ])
    }

    private func refresh() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if sim.character.isDead {
            stack.addArrangedSubview(deathScreen())
            return
        }

        // Barre de navigation
        let toolbar = makeToolbar()
        stack.addArrangedSubview(toolbar)

        // Carte identité (âge)
        stack.addArrangedSubview(identityCard())

        // Stats visibles
        stack.addArrangedSubview(statsCard())

        // Activités par catégorie
        stack.addArrangedSubview(activitiesCard())

        // Bouton next year
        let nextYear = makeButton(" vieillir  ", icon: "clock.arrow.2.circlepath", color: UIColor(red: 0.25, green: 0.35, blue: 0.6, alpha: 1)) { [weak self] in
            self?.sim.nextYear()
            self?.refresh()
        }
        stack.addArrangedSubview(nextYear)
    }

    // MARK: - Barre de navigation

    private func makeToolbar() -> UIView {
        let card = makeCard(bg: UIColor(red: 0.15, green: 0.12, blue: 0.22, alpha: 1))
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 8
        hstack.distribution = .fillProportionally

        hstack.addArrangedSubview(navButton("📊 Stats", { [weak self] in self?.openStatsScreen() }))
        hstack.addArrangedSubview(navButton("📖 Journal", { [weak self] in self?.openJournalScreen() }))

        card.addSubview(hstack)
        constrainFill(hstack, card)
        return card
    }

    private func navButton(_ title: String, _ action: @escaping () -> Void) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 14, bottom: 8, trailing: 14)
        config.background.backgroundColor = UIColor(red: 0.22, green: 0.2, blue: 0.32, alpha: 1)
        config.background.cornerRadius = 8
        btn.configuration = config
        btn.addAction(UIAction { _ in action() }, for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    // MARK: - Carte identité

    private func identityCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 6)
        let c = sim.character

        let nameLabel = makeLabel(c.name, size: 20, weight: .bold)
        nameLabel.textAlignment = .center

        let ageLabel = UILabel()
        ageLabel.text = "\(c.age)"
        ageLabel.font = .systemFont(ofSize: 54, weight: .bold)
        ageLabel.textAlignment = .center
        ageLabel.textColor = .white

        let ageSuffix = makeLabel("ans · \(c.lifeStage)", size: 15)
        ageSuffix.textAlignment = .center
        ageSuffix.textColor = UIColor(white: 0.7, alpha: 1)

        let infoRow = UIStackView()
        infoRow.axis = .horizontal
        infoRow.spacing = 16
        infoRow.distribution = .center
        if let job = c.job {
            let j = makeLabel("💼 \(job.title)", size: 13)
            infoRow.addArrangedSubview(j)
        }
        if c.married {
            let m = makeLabel("💍 Marié", size: 13)
            infoRow.addArrangedSubview(m)
        }
        if c.children > 0 {
            let ch = makeLabel("👶 \(c.children) enfant(s)", size: 13)
            infoRow.addArrangedSubview(ch)
        }
        if c.isInPrison {
            let p = makeLabel("🔒 Prison", size: 13)
            p.textColor = .systemRed
            infoRow.addArrangedSubview(p)
        }

        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(ageLabel)
        stack.addArrangedSubview(ageSuffix)
        stack.addArrangedSubview(infoRow)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    // MARK: - Stats

    private func statsCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 8)
        stack.addArrangedSubview(makeLabel("STATS", size: 13, weight: .bold))

        // 4 stats principales visibles
        let mainStats: [StatType] = [.happiness, .health, .smarts, .looks]
        for stat in mainStats {
            stack.addArrangedSubview(statBar(stat))
        }

        // Argent
        let moneyRow = UIStackView()
        moneyRow.axis = .horizontal
        moneyRow.spacing = 6
        let moneyIcon = makeLabel("💰", size: 18)
        let moneyVal = makeLabel("€\(Int(sim.character.money))", size: 18, weight: .bold)
        moneyVal.textColor = UIColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1)
        moneyRow.addArrangedSubview(moneyIcon)
        moneyRow.addArrangedSubview(moneyVal)
        stack.addArrangedSubview(moneyRow)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func statBar(_ type: StatType) -> UIView {
        let container = UIView()
        let value = sim.character.stats.value(for: type)

        let topStack = UIStackView()
        topStack.axis = .horizontal
        topStack.spacing = 8
        let label = makeLabel(type.emoji + " " + type.label, size: 12)
        let val = makeLabel("\(Int(value))", size: 12, weight: .bold)
        val.textAlignment = .right
        topStack.addArrangedSubview(label)
        topStack.addArrangedSubview(val)
        container.addSubview(topStack)

        let track = UIView()
        track.backgroundColor = UIColor(white: 0.2, alpha: 0.6)
        track.layer.cornerRadius = 6
        track.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(track)

        let fill = UIView()
        fill.backgroundColor = type.color
        fill.layer.cornerRadius = 6
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: container.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 4),
            track.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            track.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.heightAnchor.constraint(equalToConstant: 10),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: CGFloat(max(0, min(100, value))) / 100.0),
        ])
        return container
    }

    // MARK: - Activités

    private func activitiesCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 12)
        stack.addArrangedSubview(makeLabel("ACTIVITÉS", size: 13, weight: .bold))

        for category in ActivityCategory.allCases {
            let catActivities = sim.activities.filter { $0.category == category }
            if catActivities.isEmpty { continue }

            let catRow = UIStackView()
            catRow.axis = .horizontal
            catRow.spacing = 8
            catRow.distribution = .fillProportionally

            for activity in catActivities {
                let btn = makeActivityButton(activity)
                catRow.addArrangedSubview(btn)
            }

            stack.addArrangedSubview(catRow)
        }

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func makeActivityButton(_ activity: Activity) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "square.grid.2x2")
        config.title = activity.icon
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 10, bottom: 12, trailing: 10)
        config.background.backgroundColor = UIColor(red: 0.2, green: 0.18, blue: 0.28, alpha: 1)
        config.background.cornerRadius = 10
        btn.configuration = config
        btn.titleLabel?.font = .systemFont(ofSize: 22)

        let available = activity.isAvailable(sim.character)
        btn.isEnabled = available
        btn.alpha = available ? 1 : 0.35

        btn.addAction(UIAction { [weak self] _ in
            self?.sim.perform(activity: activity)
            self?.refresh()
        }, for: .touchUpInside)

        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    // MARK: - Journal

    private func openJournalScreen() {
        let vc = JournalViewController(sim: sim)
        vc.onRestart = { [weak self] in self?.refresh() }
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }

    // MARK: - Stats détaillés

    private func openStatsScreen() {
        let vc = StatsDetailViewController(sim: sim)
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }

    // MARK: - Écran de mort

    private func deathScreen() -> UIView {
        let card = makeCard(bg: UIColor(red: 0.08, green: 0.06, blue: 0.12, alpha: 1))
        let stack = makeStack(spacing: 12)
        let c = sim.character

        let icon = UIImageView(image: UIImage(systemName: "xmark.circle.fill"))
        icon.tintColor = UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
        icon.heightAnchor.constraint(equalToConstant: 70).isActive = true
        icon.widthAnchor.constraint(equalToConstant: 70).isActive = true
        icon.contentMode = .scaleAspectFit

        let title = makeLabel("FIN DE VIE", size: 24, weight: .bold)
        title.textAlignment = .center

        if let cause = c.causeOfDeath {
            let causeLabel = makeLabel(cause, size: 15)
            causeLabel.textAlignment = .center
            causeLabel.numberOfLines = 0
            stack.addArrangedSubview(causeLabel)
        }

        let ageLabel = makeLabel("\(c.age) ans", size: 40, weight: .bold)
        ageLabel.textAlignment = .center
        ageLabel.textColor = .white

        let scoreLabel = makeLabel("Score de vie : \(sim.lifeScore())", size: 18, weight: .bold)
        scoreLabel.textAlignment = .center

        let rankLabel = makeLabel(sim.lifeRank(), size: 22, weight: .bold)
        rankLabel.textAlignment = .center
        rankLabel.textColor = UIColor(red: 0.5, green: 0.6, blue: 0.9, alpha: 1)

        // Stats finales
        let statsWrap = makeCard(bg: UIColor(red: 0.15, green: 0.12, blue: 0.22, alpha: 1))
        let statsStack = makeStack(spacing: 6)
        for stat in StatType.allCases {
            statsStack.addArrangedSubview(miniStatBar(stat))
        }
        statsWrap.addSubview(statsStack)
        constrainFill(statsStack, statsWrap)

        stack.addArrangedSubview(icon)
        stack.addArrangedSubview(title)
        stack.addArrangedSubview(ageLabel)
        stack.addArrangedSubview(scoreLabel)
        stack.addArrangedSubview(rankLabel)
        stack.addArrangedSubview(statsWrap)

        let restart = makeButton("RECOMMENCER", icon: "arrow.clockwise", color: UIColor(red: 0.25, green: 0.35, blue: 0.6, alpha: 1)) { [weak self] in
            self?.sim.restart()
            self?.refresh()
        }
        stack.addArrangedSubview(restart)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func miniStatBar(_ type: StatType) -> UIView {
        let container = UIView()
        let value = sim.character.stats.value(for: type)
        let topStack = UIStackView()
        topStack.axis = .horizontal
        topStack.spacing = 8
        let label = makeLabel(type.label, size: 11)
        let val = makeLabel("\(Int(value))", size: 11, weight: .bold)
        val.textAlignment = .right
        topStack.addArrangedSubview(label)
        topStack.addArrangedSubview(val)
        container.addSubview(topStack)

        let track = UIView()
        track.backgroundColor = UIColor(white: 0.2, alpha: 0.6)
        track.layer.cornerRadius = 4
        track.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(track)
        let fill = UIView()
        fill.backgroundColor = type.color
        fill.layer.cornerRadius = 4
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: container.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 2),
            track.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            track.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.heightAnchor.constraint(equalToConstant: 6),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: CGFloat(max(0, min(100, value))) / 100.0),
        ])
        return container
    }

    // MARK: - Helpers

    private func makeCard(bg: UIColor? = nil) -> UIView {
        let view = UIView()
        view.backgroundColor = bg ?? UIColor(red: 0.14, green: 0.11, blue: 0.2, alpha: 1)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    private func makeStack(spacing: CGFloat = 8) -> UIStackView {
        let s = UIStackView()
        s.axis = .vertical
        s.spacing = spacing
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: size, weight: weight)
        l.textColor = .white
        return l
    }

    private func makeButton(_ title: String, icon: String, color: UIColor, action: @escaping () -> Void) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
        config.background.backgroundColor = color
        config.background.cornerRadius = 12
        btn.configuration = config
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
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

// MARK: - Journal

class JournalViewController: UIViewController {
    private let sim: LifeSimulator
    var onRestart: (() -> Void)?

    init(sim: LifeSimulator) {
        self.sim = sim
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.09, green: 0.07, blue: 0.16, alpha: 1)
        title = "Journal"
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
            card.backgroundColor = UIColor(red: 0.15, green: 0.12, blue: 0.22, alpha: 1)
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
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -16),
        ])
    }

    @objc private func dismissSelf() { dismiss(animated: true) }
}

// MARK: - Stats détaillés

class StatsDetailViewController: UIViewController {
    private let sim: LifeSimulator

    init(sim: LifeSimulator) {
        self.sim = sim
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.09, green: 0.07, blue: 0.16, alpha: 1)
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

        for stat in StatType.allCases {
            let container = UIView()
            container.backgroundColor = UIColor(red: 0.14, green: 0.11, blue: 0.2, alpha: 1)
            container.layer.cornerRadius = 10
            container.translatesAutoresizingMaskIntoConstraints = false

            let value = sim.character.stats.value(for: stat)
            let topStack = UIStackView()
            topStack.axis = .horizontal
            topStack.spacing = 8
            let label = UILabel()
            label.text = "\(stat.emoji) \(stat.label)"
            label.font = .systemFont(ofSize: 13)
            label.textColor = .white
            let val = UILabel()
            val.text = "\(Int(value))"
            val.font = .systemFont(ofSize: 13, weight: .bold)
            val.textAlignment = .right
            val.textColor = .white
            topStack.addArrangedSubview(label)
            topStack.addArrangedSubview(val)
            container.addSubview(topStack)

            let track = UIView()
            track.backgroundColor = UIColor(white: 0.2, alpha: 0.6)
            track.layer.cornerRadius = 6
            track.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(track)
            let fill = UIView()
            fill.backgroundColor = stat.color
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
            stack.addArrangedSubview(container)
        }

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -16),
        ])
    }

    @objc private func dismissSelf() { dismiss(animated: true) }
}

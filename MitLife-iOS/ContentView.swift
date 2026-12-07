import UIKit

class MainViewController: UIViewController {
    var sim: LifeSimulator
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var stack: UIStackView!

    init(sim: LifeSimulator) {
        self.sim = sim
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.06, blue: 0.12, alpha: 1)
        setupUI()
        refresh()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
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
        stack.spacing = 12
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
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
        ])
    }

    private func refresh() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if sim.character.isDead {
            stack.addArrangedSubview(deathScreen())
            return
        }

        // Barre de navigation
        stack.addArrangedSubview(makeNavBar())

        // Carte âge
        stack.addArrangedSubview(ageCard())

        // Stats principales
        stack.addArrangedSubview(statsCard())

        // Activités par catégorie
        stack.addArrangedSubview(activitiesCard())

        // Bouton next year
        let nextYear = makeButton(" VIEILLIR ", color: UIColor(red: 0.2, green: 0.3, blue: 0.55, alpha: 1)) { [weak self] in
            self?.sim.nextYear()
            self?.refresh()
        }
        stack.addArrangedSubview(nextYear)
    }

    // MARK: - Nav bar

    private func makeNavBar() -> UIView {
        let card = makeCard()
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 8
        hstack.distribution = .fillEqually

        hstack.addArrangedSubview(navButton("📊 Stats", { [weak self] in self?.openStats() }))
        hstack.addArrangedSubview(navButton("📖 Journal", { [weak self] in self?.openJournal() }))
        hstack.addArrangedSubview(navButton("🗑️ Nouveau", { [weak self] in
            self?.sim.restart()
            self?.refresh()
        }))

        card.addSubview(hstack)
        constrainFill(hstack, card)
        return card
    }

    private func navButton(_ title: String, _ action: @escaping () -> Void) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 12, bottom: 9, trailing: 12)
        config.background.backgroundColor = UIColor(red: 0.18, green: 0.15, blue: 0.26, alpha: 1)
        config.background.cornerRadius = 8
        btn.configuration = config
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        btn.addAction(UIAction { _ in action() }, for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    // MARK: - Carte âge

    private func ageCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 4)
        let c = sim.character

        let ageLabel = UILabel()
        ageLabel.text = "\(c.age)"
        ageLabel.font = .systemFont(ofSize: 56, weight: .black)
        ageLabel.textAlignment = .center
        ageLabel.textColor = .white

        let stageLabel = makeLabel(c.lifeStage, size: 13)
        stageLabel.textAlignment = .center
        stageLabel.textColor = UIColor(white: 0.6, alpha: 1)

        let nameLabel = makeLabel(c.name, size: 14, weight: .semibold)
        nameLabel.textAlignment = .center
        nameLabel.textColor = UIColor(white: 0.8, alpha: 1)

        let infoRow = UIStackView()
        infoRow.axis = .horizontal
        infoRow.spacing = 14
        infoRow.distribution = .center
        if let job = c.job {
            let j = makeLabel("💼 \(job.title)", size: 12)
            infoRow.addArrangedSubview(j)
        }
        if c.married {
            let m = makeLabel("💍 Marié", size: 12)
            infoRow.addArrangedSubview(m)
        }
        if c.children > 0 {
            let ch = makeLabel("👶 \(c.children)", size: 12)
            infoRow.addArrangedSubview(ch)
        }
        if c.isInPrison {
            let p = makeLabel("🔒 Prison", size: 12)
            p.textColor = UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1)
            infoRow.addArrangedSubview(p)
        }

        let edLabel = makeLabel("📚 \(c.educationLabel)", size: 11)
        edLabel.textAlignment = .center
        edLabel.textColor = UIColor(white: 0.5, alpha: 1)

        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(ageLabel)
        stack.addArrangedSubview(stageLabel)
        stack.addArrangedSubview(infoRow)
        stack.addArrangedSubview(edLabel)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    // MARK: - Stats

    private func statsCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 7)
        let c = sim.character

        let title = makeLabel("STATS", size: 11, weight: .bold)
        title.textColor = UIColor(white: 0.5, alpha: 1)
        stack.addArrangedSubview(title)

        for stat in [StatType.happiness, StatType.health, StatType.smarts, StatType.looks] {
            stack.addArrangedSubview(statBar(stat))
        }

        let moneyRow = UIStackView()
        moneyRow.axis = .horizontal
        moneyRow.spacing = 6
        let moneyIcon = makeLabel("💰", size: 16)
        let moneyVal = makeLabel("€\(Int(c.money))", size: 16, weight: .bold)
        moneyVal.textColor = UIColor(red: 0.3, green: 0.75, blue: 0.35, alpha: 1)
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
        let label = makeLabel(type.shortLabel, size: 11)
        let val = makeLabel("\(Int(value))", size: 11, weight: .bold)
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
            topStack.topAnchor.constraint(equalTo: container.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 3),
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
        let stack = makeStack(spacing: 10)
        let title = makeLabel("ACTIVITÉS", size: 11, weight: .bold)
        title.textColor = UIColor(white: 0.5, alpha: 1)
        stack.addArrangedSubview(title)

        for category in ActivityCategory.allCases {
            let catActivities = sim.activities.filter { $0.category == category }
            if catActivities.isEmpty { continue }

            let catHeader = UIStackView()
            catHeader.axis = .horizontal
            catHeader.spacing = 6
            let catIcon = makeLabel(category.icon, size: 13)
            let catName = makeLabel(category.rawValue, size: 11, weight: .bold)
            catName.textColor = UIColor(white: 0.6, alpha: 1)
            catHeader.addArrangedSubview(catIcon)
            catHeader.addArrangedSubview(catName)
            stack.addArrangedSubview(catHeader)

            let grid = UIStackView()
            grid.axis = .horizontal
            grid.spacing = 8
            grid.distribution = .fillEqually
            for activity in catActivities {
                grid.addArrangedSubview(activityButton(activity))
            }
            stack.addArrangedSubview(grid)
        }

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func activityButton(_ activity: Activity) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "circle")
        config.title = activity.icon
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 8, bottom: 12, trailing: 8)
        config.background.backgroundColor = UIColor(red: 0.16, green: 0.14, blue: 0.24, alpha: 1)
        config.background.cornerRadius = 10
        btn.configuration = config
        btn.titleLabel?.font = .systemFont(ofSize: 22)

        let available = activity.isAvailable(sim.character)
        btn.isEnabled = available
        btn.alpha = available ? 1 : 0.3

        btn.addAction(UIAction { [weak self] _ in
            self?.sim.perform(activity: activity)
            self?.refresh()
        }, for: .touchUpInside)

        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }

    // MARK: - Écran de mort

    private func deathScreen() -> UIView {
        let card = makeCard(bg: UIColor(red: 0.05, green: 0.04, blue: 0.09, alpha: 1))
        let stack = makeStack(spacing: 14)
        let c = sim.character

        let icon = UIImageView(image: UIImage(systemName: "xmark.circle.fill"))
        icon.tintColor = UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
        icon.heightAnchor.constraint(equalToConstant: 64).isActive = true
        icon.widthAnchor.constraint(equalToConstant: 64).isActive = true
        icon.contentMode = .scaleAspectFit

        let title = makeLabel("FIN DE VIE", size: 22, weight: .bold)
        title.textAlignment = .center

        if let cause = c.causeOfDeath {
            let causeLabel = makeLabel(cause, size: 14)
            causeLabel.textAlignment = .center
            causeLabel.numberOfLines = 0
            stack.addArrangedSubview(causeLabel)
        }

        let ageLabel = makeLabel("\(c.age) ans", size: 38, weight: .black)
        ageLabel.textAlignment = .center
        ageLabel.textColor = .white

        let scoreLabel = makeLabel("Score : \(sim.lifeScore())", size: 17, weight: .bold)
        scoreLabel.textAlignment = .center

        let rankLabel = makeLabel(sim.lifeRank(), size: 20, weight: .bold)
        rankLabel.textAlignment = .center
        rankLabel.textColor = UIColor(red: 0.5, green: 0.6, blue: 0.9, alpha: 1)

        // Stats finales
        let statsWrap = makeCard(bg: UIColor(red: 0.13, green: 0.11, blue: 0.2, alpha: 1))
        let statsStack = makeStack(spacing: 5)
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

        let restart = makeButton(" RECOMMENCER ", color: UIColor(red: 0.2, green: 0.3, blue: 0.55, alpha: 1)) { [weak self] in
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
        let label = makeLabel(type.emoji + " " + type.shortLabel, size: 10)
        let val = makeLabel("\(Int(value))", size: 10, weight: .bold)
        val.textAlignment = .right
        val.textColor = UIColor(white: 0.8, alpha: 1)
        topStack.addArrangedSubview(label)
        topStack.addArrangedSubview(val)
        container.addSubview(topStack)

        let track = UIView()
        track.backgroundColor = UIColor(white: 0.15, alpha: 0.7)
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

    // MARK: - Écrans secondaires

    private func openStats() {
        let vc = StatsDetailViewController(sim: sim)
        present(UINavigationController(rootViewController: vc), animated: true)
    }

    private func openJournal() {
        let vc = JournalViewController(sim: sim)
        present(UINavigationController(rootViewController: vc), animated: true)
    }

    // MARK: - Helpers

    private func makeCard(bg: UIColor? = nil) -> UIView {
        let view = UIView()
        view.backgroundColor = bg ?? UIColor(red: 0.12, green: 0.1, blue: 0.18, alpha: 1)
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

import UIKit

class ViewController: UIViewController {
    private var sim = LifeSimulator()
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var stack: UIStackView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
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
        stack.spacing = 16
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
        // Reconstruire tout le contenu
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        if sim.character.isDead {
            stack.addArrangedSubview(gameOverCard())
            let restart = makeButton("Recommencer", systemImage: "arrow.clockwise", color: .systemBlue) { [weak self] in
                self?.sim.restart()
                self?.refresh()
            }
            stack.addArrangedSubview(restart)
            return
        }

        stack.addArrangedSubview(identityCard())
        stack.addArrangedSubview(statsCard())
        stack.addArrangedSubview(actionsCard())

        let nextYear = makeButton("Avancer d'un an", systemImage: "clock.arrow.2.circlepath", color: .systemBlue) { [weak self] in
            self?.sim.nextYear()
            self?.refresh()
        }
        stack.addArrangedSubview(nextYear)

        stack.addArrangedSubview(journalCard())
    }

    // MARK: - Cartes

    private func identityCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 8)
        let c = sim.character

        let icon = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
        icon.tintColor = .systemBlue
        icon.heightAnchor.constraint(equalToConstant: 50).isActive = true
        icon.widthAnchor.constraint(equalToConstant: 50).isActive = true
        icon.contentMode = .scaleAspectFit

        let name = makeLabel(c.name, size: 22, weight: .bold)
        name.textAlignment = .center

        let ageLabel = makeLabel("\(c.age) ans · \(c.lifeStage)", size: 14)
        ageLabel.textAlignment = .center
        ageLabel.textColor = .secondaryLabel

        if let job = c.job {
            let jobLabel = UILabel()
            jobLabel.text = "💼 \(job.title)"
            jobLabel.font = .systemFont(ofSize: 14)
            jobLabel.textAlignment = .center
            stack.addArrangedSubview(jobLabel)
        } else {
            let jobLabel = makeLabel("Sans emploi", size: 14)
            jobLabel.textAlignment = .center
            jobLabel.textColor = .secondaryLabel
            stack.addArrangedSubview(jobLabel)
        }

        let bottomRow = UIStackView()
        bottomRow.axis = .horizontal
        bottomRow.spacing = 16
        if let partner = c.partnerName {
            let p = makeLabel("❤ \(partner)", size: 13)
            bottomRow.addArrangedSubview(p)
        }
        if c.children > 0 {
            let ch = makeLabel("👥 \(c.children) enfant(s)", size: 13)
            bottomRow.addArrangedSubview(ch)
        }

        stack.addArrangedSubview(icon)
        stack.addArrangedSubview(name)
        stack.addArrangedSubview(ageLabel)
        stack.addArrangedSubview(bottomRow)
        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func statsCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 6)
        let c = sim.character

        stack.addArrangedSubview(makeLabel("Statuts", size: 17, weight: .bold))

        stack.addArrangedSubview(statBar("Santé", value: c.stats.health, color: .systemGreen))
        stack.addArrangedSubview(statBar("Bonheur", value: c.stats.happiness, color: .systemYellow))
        stack.addArrangedSubview(statBar("Intelligence", value: c.stats.intelligence, color: .systemBlue))
        stack.addArrangedSubview(statBar("Beauté", value: c.stats.looks, color: .systemPink))
        stack.addArrangedSubview(statBar("Force", value: c.stats.strength, color: .systemPurple))

        let money = makeLabel("💰 \(Int(c.money))€", size: 22, weight: .bold)
        money.textAlignment = .right
        money.textColor = .systemGreen
        stack.addArrangedSubview(money)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func statBar(_ label: String, value: Int, color: UIColor) -> UIView {
        let container = UIView()
        let topStack = UIStackView()
        topStack.axis = .horizontal
        topStack.spacing = 8

        let lbl = makeLabel(label, size: 12)
        let val = makeLabel("\(value)", size: 12, weight: .bold)
        val.textAlignment = .right
        topStack.addArrangedSubview(lbl)
        topStack.addArrangedSubview(val)
        container.addSubview(topStack)

        let track = UIView()
        track.backgroundColor = UIColor.secondarySystemBackground
        track.layer.cornerRadius = 4
        track.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(track)

        let fill = UIView()
        fill.backgroundColor = color
        fill.layer.cornerRadius = 4
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: container.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 4),
            track.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            track.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            track.heightAnchor.constraint(equalToConstant: 8),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: CGFloat(value) / 100.0),
        ])
        return container
    }

    private func actionsCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 10)
        stack.addArrangedSubview(makeLabel("Activités", size: 17, weight: .bold))

        for activity in sim.activities {
            let btn = makeButton(activity.name, systemImage: activity.icon, color: .systemBlue) { [weak self] in
                self?.sim.perform(activity: activity)
                self?.refresh()
            }
            btn.alpha = activity.isAvailable(sim.character) ? 1 : 0.4
            btn.isEnabled = activity.isAvailable(sim.character)
            stack.addArrangedSubview(btn)
        }

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func journalCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 8)
        stack.addArrangedSubview(makeLabel("Journal", size: 17, weight: .bold))

        let container = UIView()
        let logStack = makeStack(spacing: 4)
        for entry in sim.character.lifeLog.prefix(20) {
            let lbl = makeLabel("• \(entry)", size: 13)
            lbl.numberOfLines = 0
            logStack.addArrangedSubview(lbl)
        }
        container.addSubview(logStack)
        logStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            logStack.topAnchor.constraint(equalTo: container.topAnchor),
            logStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            logStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            logStack.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
        let wrapper = UIView()
        wrapper.addSubview(container)
        container.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: wrapper.topAnchor),
            container.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            container.heightAnchor.constraint(equalToConstant: 160),
        ])
        stack.addArrangedSubview(wrapper)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    private func gameOverCard() -> UIView {
        let card = makeCard()
        let stack = makeStack(spacing: 12)
        let c = sim.character

        let icon = UIImageView(image: UIImage(systemName: "xmark.circle.fill"))
        icon.tintColor = .systemRed
        icon.heightAnchor.constraint(equalToConstant: 60).isActive = true
        icon.widthAnchor.constraint(equalToConstant: 60).isActive = true
        icon.contentMode = .scaleAspectFit

        stack.addArrangedSubview(icon)
        stack.addArrangedSubview(centerLabel("Fin de vie", size: 22, weight: .bold))

        if let cause = c.causeOfDeath {
            let causeLabel = makeLabel("Cause : \(cause)", size: 14)
            causeLabel.textAlignment = .center
            causeLabel.numberOfLines = 0
            stack.addArrangedSubview(causeLabel)
        }

        stack.addArrangedSubview(centerLabel("\(c.age) ans", size: 30, weight: .bold))
        stack.addArrangedSubview(centerLabel("Score : \(sim.lifeScore())", size: 17, weight: .bold))

        let rank = makeLabel(sim.lifeRank(), size: 22, weight: .bold)
        rank.textAlignment = .center
        rank.textColor = .systemBlue
        stack.addArrangedSubview(rank)

        card.addSubview(stack)
        constrainFill(stack, card)
        return card
    }

    // MARK: - Helpers

    private func makeCard() -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor.secondarySystemBackground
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
        return l
    }

    private func centerLabel(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> UILabel {
        let l = makeLabel(text, size: size, weight: weight)
        l.textAlignment = .center
        return l
    }

    private func makeButton(_ title: String, systemImage: String, color: UIColor, action: @escaping () -> Void) -> UIButton {
        let btn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = UIImage(systemName: systemImage)
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        btn.configuration = config
        btn.backgroundColor = color
        btn.configuration?.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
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

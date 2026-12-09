import UIKit

final class ViewController: UIViewController {
    private let defaults = UserDefaults(suiteName: "group.com.sorani.keyboard") ?? .standard

    private let soundSwitch = UISwitch()
    private let autocorrectSwitch = UISwitch()
    private let hapticSwitch = UISwitch()
    private let numberRowSwitch = UISwitch()
    private let testField = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "کوردیی سۆرانی"
        view.backgroundColor = .systemGroupedBackground

        setupUI()
        loadPreferences()
    }

    private func loadPreferences() {
        soundSwitch.isOn = defaults.object(forKey: "soundEnabled") as? Bool ?? true
        autocorrectSwitch.isOn = defaults.object(forKey: "autocorrectEnabled") as? Bool ?? true
        hapticSwitch.isOn = defaults.object(forKey: "hapticEnabled") as? Bool ?? false
        numberRowSwitch.isOn = defaults.object(forKey: "numberRowEnabled") as? Bool ?? false
    }

    @objc private func preferenceChanged() {
        defaults.set(soundSwitch.isOn, forKey: "soundEnabled")
        defaults.set(autocorrectSwitch.isOn, forKey: "autocorrectEnabled")
        defaults.set(hapticSwitch.isOn, forKey: "hapticEnabled")
        defaults.set(numberRowSwitch.isOn, forKey: "numberRowEnabled")
        defaults.synchronize()
    }

    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        // Setup Card
        let setupCard = makeCard()
        let setupTitle = UILabel()
        setupTitle.text = "Enable Sorani Kurdish Keyboard"
        setupTitle.font = .preferredFont(forTextStyle: .headline)

        let setupBody = UILabel()
        setupBody.numberOfLines = 0
        setupBody.font = .preferredFont(forTextStyle: .subheadline)
        setupBody.textColor = .secondaryLabel
        setupBody.text = """
        1. Open iPhone Settings → General → Keyboard → Keyboards
        2. Tap Add New Keyboard… and choose Sorani Keyboard
        3. Tap Sorani Keyboard in the list and enable Allow Full Access for native key click sounds and saved settings
        4. Tap the Globe icon on your keyboard to switch to کوردی
        """

        let settingsBtn = UIButton(type: .system)
        settingsBtn.setTitle("Open Keyboard Settings", for: .normal)
        settingsBtn.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        settingsBtn.backgroundColor = .systemBlue
        settingsBtn.setTitleColor(.white, for: .normal)
        settingsBtn.layer.cornerRadius = 10
        settingsBtn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        settingsBtn.addTarget(self, action: #selector(openSettings), for: .touchUpInside)

        let setupStack = UIStackView(arrangedSubviews: [setupTitle, setupBody, settingsBtn])
        setupStack.axis = .vertical
        setupStack.spacing = 10
        embed(setupStack, in: setupCard)
        stack.addArrangedSubview(setupCard)

        // Settings Card
        let prefsCard = makeCard()
        let prefsStack = UIStackView(arrangedSubviews: [
            makeToggleRow(title: "Apple Key Click Sounds", subtitle: "Native iOS key press & delete clicks", toggle: soundSwitch),
            makeDivider(),
            makeToggleRow(title: "Auto-Correction & Suggestions", subtitle: "Sorani Kurdish word predictions", toggle: autocorrectSwitch),
            makeDivider(),
            makeToggleRow(title: "Haptic Feedback", subtitle: "Subtle vibration on key tap", toggle: hapticSwitch),
            makeDivider(),
            makeToggleRow(title: "Number Row", subtitle: "Show digits above the top row", toggle: numberRowSwitch)
        ])
        prefsStack.axis = .vertical
        prefsStack.spacing = 10
        embed(prefsStack, in: prefsCard)
        stack.addArrangedSubview(prefsCard)

        // Test Area Card
        let testCard = makeCard()
        let testLabel = UILabel()
        testLabel.text = "Test Keyboard Here"
        testLabel.font = .preferredFont(forTextStyle: .headline)

        testField.font = .systemFont(ofSize: 18)
        testField.textAlignment = .right
        testField.semanticContentAttribute = .forceRightToLeft
        testField.backgroundColor = .tertiarySystemGroupedBackground
        testField.layer.cornerRadius = 10
        testField.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        testField.heightAnchor.constraint(equalToConstant: 120).isActive = true

        let testStack = UIStackView(arrangedSubviews: [testLabel, testField])
        testStack.axis = .vertical
        testStack.spacing = 8
        embed(testStack, in: testCard)
        stack.addArrangedSubview(testCard)
    }

    @objc private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 14
        return v
    }

    private func embed(_ child: UIView, in container: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            child.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            child.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
            child.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14)
        ])
    }

    private func makeToggleRow(title: String, subtitle: String, toggle: UISwitch) -> UIView {
        toggle.addTarget(self, action: #selector(preferenceChanged), for: .valueChanged)

        let titleLbl = UILabel()
        titleLbl.text = title
        titleLbl.font = .preferredFont(forTextStyle: .body)

        let subLbl = UILabel()
        subLbl.text = subtitle
        subLbl.font = .preferredFont(forTextStyle: .caption1)
        subLbl.textColor = .secondaryLabel

        let textStack = UIStackView(arrangedSubviews: [titleLbl, subLbl])
        textStack.axis = .vertical
        textStack.spacing = 2

        let row = UIStackView(arrangedSubviews: [textStack, toggle])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        return row
    }

    private func makeDivider() -> UIView {
        let d = UIView()
        d.backgroundColor = .separator
        d.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
        return d
    }
}

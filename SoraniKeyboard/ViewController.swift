import UIKit

final class ViewController: UIViewController {
    private let defaults = UserDefaults(suiteName: "group.com.sorani.keyboard") ?? .standard

    private let soundSwitch = UISwitch()
    private let autocorrectSwitch = UISwitch()
    private let hapticSwitch = UISwitch()
    private let numberRowSwitch = UISwitch()
    private let aiSwitch = UISwitch()
    private let aiProviderControl = UISegmentedControl(items: ["Gemini (Free)", "OpenAI"])
    private let aiKeyField = UITextField()
    private let verifyKeyButton = UIButton(type: .system)
    private let aiVerifyStatusLabel = UILabel()
    private let themeControl = UISegmentedControl(items: ["System", "Light", "Dark"])
    private let testField = UITextView()
    private let placeholderLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "KurdKey"
        view.backgroundColor = .systemGroupedBackground

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        setupUI()
        loadPreferences()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func loadPreferences() {
        soundSwitch.isOn = defaults.object(forKey: "soundEnabled") as? Bool ?? true
        autocorrectSwitch.isOn = defaults.object(forKey: "autocorrectEnabled") as? Bool ?? true
        hapticSwitch.isOn = defaults.object(forKey: "hapticEnabled") as? Bool ?? true
        numberRowSwitch.isOn = defaults.object(forKey: "numberRowEnabled") as? Bool ?? false
        aiSwitch.isOn = defaults.object(forKey: "aiEnabled") as? Bool ?? true
        aiProviderControl.selectedSegmentIndex = defaults.object(forKey: "aiProvider") as? Int ?? 0
        aiKeyField.text = defaults.string(forKey: "aiApiKey") ?? ""
        themeControl.selectedSegmentIndex = defaults.object(forKey: "keyboardTheme") as? Int ?? 0
    }

    @objc private func preferenceChanged() {
        defaults.set(soundSwitch.isOn, forKey: "soundEnabled")
        defaults.set(autocorrectSwitch.isOn, forKey: "autocorrectEnabled")
        defaults.set(hapticSwitch.isOn, forKey: "hapticEnabled")
        defaults.set(numberRowSwitch.isOn, forKey: "numberRowEnabled")
        defaults.set(aiSwitch.isOn, forKey: "aiEnabled")
        defaults.set(aiProviderControl.selectedSegmentIndex, forKey: "aiProvider")
        defaults.set(aiKeyField.text ?? "", forKey: "aiApiKey")
        defaults.set(themeControl.selectedSegmentIndex, forKey: "keyboardTheme")
        defaults.synchronize()
    }

    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -28),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        // 1. Hero Header Card
        let heroCard = makeCard()
        let iconView = UIImageView()
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.layer.cornerRadius = 15
        iconView.clipsToBounds = true
        iconView.contentMode = .scaleAspectFill
        iconView.backgroundColor = UIColor(red: 0.08, green: 0.14, blue: 0.25, alpha: 1.0)
        if let appIcon = UIImage(named: "AppIcon60x60") ?? UIImage(named: "AppIcon") {
            iconView.image = appIcon
        } else {
            let cfg = UIImage.SymbolConfiguration(pointSize: 28, weight: .semibold)
            iconView.image = UIImage(systemName: "keyboard", withConfiguration: cfg)
            iconView.tintColor = .white
            iconView.contentMode = .center
        }
        iconView.widthAnchor.constraint(equalToConstant: 60).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 60).isActive = true

        let heroTitle = UILabel()
        heroTitle.text = "KurdKey — کوردیی سۆرانی"
        heroTitle.font = .systemFont(ofSize: 20, weight: .bold)

        let heroSub = UILabel()
        heroSub.text = "Authentic iOS Sorani Kurdish Keyboard"
        heroSub.font = .preferredFont(forTextStyle: .subheadline)
        heroSub.textColor = .secondaryLabel

        let heroTextStack = UIStackView(arrangedSubviews: [heroTitle, heroSub])
        heroTextStack.axis = .vertical
        heroTextStack.spacing = 3

        let heroRow = UIStackView(arrangedSubviews: [iconView, heroTextStack])
        heroRow.axis = .horizontal
        heroRow.alignment = .center
        heroRow.spacing = 14
        embed(heroRow, in: heroCard)
        stack.addArrangedSubview(heroCard)

        // 2. Setup Card
        stack.addArrangedSubview(makeSectionHeader("SETUP"))
        let setupCard = makeCard()
        let setupSteps = UIStackView(arrangedSubviews: [
            makeStepRow(number: "1", text: "Go to Settings → General → Keyboard → Keyboards"),
            makeStepRow(number: "2", text: "Tap Add New Keyboard… and choose کوردیی سۆرانی • KurdKey"),
            makeStepRow(number: "3", text: "Tap it in the list and turn ON Allow Full Access for Apple click sounds & saved settings")
        ])
        setupSteps.axis = .vertical
        setupSteps.spacing = 10

        let settingsBtn = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = "Open Keyboard Settings"
        config.image = UIImage(systemName: "gearshape.fill")
        config.imagePadding = 8
        config.cornerStyle = .medium
        settingsBtn.configuration = config
        settingsBtn.heightAnchor.constraint(equalToConstant: 46).isActive = true
        settingsBtn.addTarget(self, action: #selector(openSettings), for: .touchUpInside)

        let setupStack = UIStackView(arrangedSubviews: [setupSteps, settingsBtn])
        setupStack.axis = .vertical
        setupStack.spacing = 14
        embed(setupStack, in: setupCard)
        stack.addArrangedSubview(setupCard)

        // 3. Preferences Card
        stack.addArrangedSubview(makeSectionHeader("PREFERENCES"))
        let prefsCard = makeCard()
        themeControl.addTarget(self, action: #selector(preferenceChanged), for: .valueChanged)

        let themeTitle = UILabel()
        themeTitle.text = "Keyboard Appearance"
        themeTitle.font = .preferredFont(forTextStyle: .body)

        let themeIcon = makeIconBadge(symbol: "circle.lefthalf.filled", color: .systemIndigo)
        let themeHeader = UIStackView(arrangedSubviews: [themeIcon, themeTitle])
        themeHeader.axis = .horizontal
        themeHeader.alignment = .center
        themeHeader.spacing = 12

        let themeStack = UIStackView(arrangedSubviews: [themeHeader, themeControl])
        themeStack.axis = .vertical
        themeStack.spacing = 10

        let prefsStack = UIStackView(arrangedSubviews: [
            makeToggleRow(
                symbol: "speaker.wave.2.fill",
                color: .systemBlue,
                title: "Apple Key Click Sounds",
                subtitle: "Native iOS pop/click audio on every key",
                toggle: soundSwitch
            ),
            makeDivider(),
            makeToggleRow(
                symbol: "text.badge.checkmark",
                color: .systemGreen,
                title: "Auto-Correction & Suggestions",
                subtitle: "Show prediction bar and auto-correct on space",
                toggle: autocorrectSwitch
            ),
            makeDivider(),
            makeToggleRow(
                symbol: "hand.tap.fill",
                color: .systemOrange,
                title: "Haptic Feedback",
                subtitle: "Subtle iOS tap vibration on key press",
                toggle: hapticSwitch
            ),
            makeDivider(),
            makeToggleRow(
                symbol: "123.rectangle.fill",
                color: .systemPurple,
                title: "Number Row",
                subtitle: "Show Kurdish digits above the top row",
                toggle: numberRowSwitch
            ),
            makeDivider(),
            themeStack
        ])
        prefsStack.axis = .vertical
        prefsStack.spacing = 12
        embed(prefsStack, in: prefsCard)
        stack.addArrangedSubview(prefsCard)

        // 3.5 AI Assistant Card
        stack.addArrangedSubview(makeSectionHeader("AI ASSISTANT"))
        let aiCard = makeCard()
        aiProviderControl.addTarget(self, action: #selector(preferenceChanged), for: .valueChanged)

        aiKeyField.placeholder = "Paste Gemini or OpenAI API key"
        aiKeyField.isSecureTextEntry = true
        aiKeyField.autocapitalizationType = .none
        aiKeyField.autocorrectionType = .no
        aiKeyField.borderStyle = .roundedRect
        aiKeyField.clearButtonMode = .whileEditing
        aiKeyField.addTarget(self, action: #selector(preferenceChanged), for: .editingChanged)

        var verifyCfg = UIButton.Configuration.tinted()
        verifyCfg.title = "Save & Verify API Key"
        verifyCfg.image = UIImage(systemName: "checkmark.shield.fill")
        verifyCfg.imagePadding = 6
        verifyCfg.cornerStyle = .medium
        verifyKeyButton.configuration = verifyCfg
        verifyKeyButton.heightAnchor.constraint(equalToConstant: 40).isActive = true
        verifyKeyButton.addTarget(self, action: #selector(verifyAPIKeyTapped), for: .touchUpInside)

        aiVerifyStatusLabel.font = .preferredFont(forTextStyle: .footnote)
        aiVerifyStatusLabel.numberOfLines = 0
        aiVerifyStatusLabel.isHidden = true

        let aiNote = UILabel()
        aiNote.text = "Works offline for smart Sorani predictions, spelling fix, and formal templates. Add a free Gemini or OpenAI key for Kurdish ↔ English translation & AI rewrite (requires Allow Full Access in Keyboard Settings)."
        aiNote.font = .preferredFont(forTextStyle: .caption1)
        aiNote.textColor = .secondaryLabel
        aiNote.numberOfLines = 0

        let aiStack = UIStackView(arrangedSubviews: [
            makeToggleRow(
                symbol: "sparkles",
                color: .systemIndigo,
                title: "AI Toolbar (✨)",
                subtitle: "Fix grammar, translate, smart reply & formal tone",
                toggle: aiSwitch
            ),
            makeDivider(),
            aiProviderControl,
            aiKeyField,
            verifyKeyButton,
            aiVerifyStatusLabel,
            aiNote
        ])
        aiStack.axis = .vertical
        aiStack.spacing = 10
        embed(aiStack, in: aiCard)
        stack.addArrangedSubview(aiCard)

        // 4. Test Area Card
        stack.addArrangedSubview(makeSectionHeader("TEST KEYBOARD"))
        let testCard = makeCard()

        let clearBtn = UIButton(type: .system)
        clearBtn.setTitle("Clear", for: .normal)
        clearBtn.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        clearBtn.addTarget(self, action: #selector(clearTestField), for: .touchUpInside)

        let testHeaderLbl = UILabel()
        testHeaderLbl.text = "Tap below & switch to KurdKey"
        testHeaderLbl.font = .preferredFont(forTextStyle: .subheadline)
        testHeaderLbl.textColor = .secondaryLabel

        let testHeader = UIStackView(arrangedSubviews: [testHeaderLbl, clearBtn])
        testHeader.axis = .horizontal
        testHeader.distribution = .equalSpacing

        testField.font = .systemFont(ofSize: 19)
        testField.textAlignment = .right
        testField.semanticContentAttribute = .forceRightToLeft
        testField.backgroundColor = .tertiarySystemGroupedBackground
        testField.layer.cornerRadius = 10
        testField.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        testField.heightAnchor.constraint(equalToConstant: 120).isActive = true
        testField.delegate = self

        placeholderLabel.text = "لێرە بنووسە..."
        placeholderLabel.font = .systemFont(ofSize: 18)
        placeholderLabel.textColor = .tertiaryLabel
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        testField.addSubview(placeholderLabel)
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: testField.topAnchor, constant: 12),
            placeholderLabel.trailingAnchor.constraint(equalTo: testField.trailingAnchor, constant: -16)
        ])

        let testStack = UIStackView(arrangedSubviews: [testHeader, testField])
        testStack.axis = .vertical
        testStack.spacing = 8
        embed(testStack, in: testCard)
        stack.addArrangedSubview(testCard)
    }

    @objc private func clearTestField() {
        testField.text = ""
        placeholderLabel.isHidden = false
    }

    @objc private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    @objc private func verifyAPIKeyTapped() {
        view.endEditing(true)
        preferenceChanged()

        let key = (aiKeyField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            aiVerifyStatusLabel.text = "⚠️ Please paste your API key first."
            aiVerifyStatusLabel.textColor = .systemOrange
            aiVerifyStatusLabel.isHidden = false
            return
        }

        verifyKeyButton.isEnabled = false
        aiVerifyStatusLabel.text = "⏳ Verifying key..."
        aiVerifyStatusLabel.textColor = .secondaryLabel
        aiVerifyStatusLabel.isHidden = false

        let isGemini = aiProviderControl.selectedSegmentIndex == 0
        let req: URLRequest
        if isGemini {
            let encoded = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
            guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(encoded)") else { return }
            var r = URLRequest(url: url)
            r.httpMethod = "POST"
            r.timeoutInterval = 15
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
            r.httpBody = try? JSONSerialization.data(withJSONObject: ["contents": [["parts": [["text": "Reply with OK"]]]]])
            req = r
        } else {
            guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else { return }
            var r = URLRequest(url: url)
            r.httpMethod = "POST"
            r.timeoutInterval = 15
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
            r.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            r.httpBody = try? JSONSerialization.data(withJSONObject: [
                "model": "gpt-4o-mini",
                "messages": [["role": "user", "content": "Reply with OK"]],
                "max_tokens": 5
            ])
            req = r
        }

        URLSession.shared.dataTask(with: req) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.verifyKeyButton.isEnabled = true
                if let error = error {
                    self.aiVerifyStatusLabel.text = "❌ \(error.localizedDescription)"
                    self.aiVerifyStatusLabel.textColor = .systemRed
                    return
                }
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    self.aiVerifyStatusLabel.text = "❌ Invalid response from server."
                    self.aiVerifyStatusLabel.textColor = .systemRed
                    return
                }
                if let errObj = json["error"] as? [String: Any], let msg = errObj["message"] as? String {
                    self.aiVerifyStatusLabel.text = "❌ \(msg)"
                    self.aiVerifyStatusLabel.textColor = .systemRed
                    return
                }
                self.aiVerifyStatusLabel.text = "✅ Verified & saved! Make sure Allow Full Access is ON in Keyboard Settings."
                self.aiVerifyStatusLabel.textColor = .systemGreen
            }
        }.resume()
    }

    private func makeSectionHeader(_ text: String) -> UILabel {
        let lbl = UILabel()
        lbl.text = "  \(text)"
        lbl.font = .systemFont(ofSize: 12, weight: .semibold)
        lbl.textColor = .secondaryLabel
        return lbl
    }

    private func makeCard() -> UIView {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 16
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

    private func makeStepRow(number: String, text: String) -> UIView {
        let badge = UILabel()
        badge.text = number
        badge.font = .systemFont(ofSize: 13, weight: .bold)
        badge.textColor = .white
        badge.textAlignment = .center
        badge.backgroundColor = .systemBlue
        badge.layer.cornerRadius = 11
        badge.clipsToBounds = true
        badge.widthAnchor.constraint(equalToConstant: 22).isActive = true
        badge.heightAnchor.constraint(equalToConstant: 22).isActive = true

        let lbl = UILabel()
        lbl.text = text
        lbl.numberOfLines = 0
        lbl.font = .preferredFont(forTextStyle: .subheadline)

        let row = UIStackView(arrangedSubviews: [badge, lbl])
        row.axis = .horizontal
        row.alignment = .top
        row.spacing = 10
        return row
    }

    private func makeIconBadge(symbol: String, color: UIColor) -> UIView {
        let box = UIView()
        box.backgroundColor = color
        box.layer.cornerRadius = 7
        box.widthAnchor.constraint(equalToConstant: 30).isActive = true
        box.heightAnchor.constraint(equalToConstant: 30).isActive = true

        let img = UIImageView(image: UIImage(systemName: symbol))
        img.tintColor = .white
        img.contentMode = .scaleAspectFit
        img.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(img)
        NSLayoutConstraint.activate([
            img.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            img.centerYAnchor.constraint(equalTo: box.centerYAnchor),
            img.widthAnchor.constraint(equalToConstant: 18),
            img.heightAnchor.constraint(equalToConstant: 18)
        ])
        return box
    }

    private func makeToggleRow(symbol: String, color: UIColor, title: String, subtitle: String, toggle: UISwitch) -> UIView {
        toggle.addTarget(self, action: #selector(preferenceChanged), for: .valueChanged)

        let icon = makeIconBadge(symbol: symbol, color: color)

        let titleLbl = UILabel()
        titleLbl.text = title
        titleLbl.font = .preferredFont(forTextStyle: .body)

        let subLbl = UILabel()
        subLbl.text = subtitle
        subLbl.font = .preferredFont(forTextStyle: .caption1)
        subLbl.textColor = .secondaryLabel
        subLbl.numberOfLines = 0

        let textStack = UIStackView(arrangedSubviews: [titleLbl, subLbl])
        textStack.axis = .vertical
        textStack.spacing = 2

        let row = UIStackView(arrangedSubviews: [icon, textStack, toggle])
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

extension ViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
}

import UIKit

final class KeyboardViewController: UIInputViewController, UIInputViewAudioFeedback {

    // Enables native Apple keyboard click sounds via UIDevice.current.playInputClick()
    var enableInputClicksWhenVisible: Bool { true }

    private enum KeyboardPage {
        case letters
        case shiftedLetters
        case numbers
        case symbols
        case emoji
    }

    private let defaults = UserDefaults(suiteName: "group.com.sorani.keyboard") ?? .standard

    private var currentPage: KeyboardPage = .letters
    private var isAIMenuOpen = false
    private var showNumberRow: Bool { defaults.object(forKey: "numberRowEnabled") as? Bool ?? false }
    private var soundEnabled: Bool { defaults.object(forKey: "soundEnabled") as? Bool ?? true }
    private var autocorrectEnabled: Bool { defaults.object(forKey: "autocorrectEnabled") as? Bool ?? true }
    private var hapticEnabled: Bool { defaults.object(forKey: "hapticEnabled") as? Bool ?? true }
    private var aiEnabled: Bool { defaults.object(forKey: "aiEnabled") as? Bool ?? true }

    private let mainStack = UIStackView()
    private let topBarContainer = UIView()
    private let suggestionBar = UIStackView()
    private let aiButton = UIButton(type: .system)
    private var suggestionButtons: [UIButton] = []
    private let aiToolbar = UIStackView()
    private let aiStatusLabel = UILabel()
    private let rowsStack = UIStackView()

    private var deleteTimer: Timer?
    private var keyPreviewView: UIView?
    private var alternatesPopup: UIView?
    private var activeAlternateButtons: [UIButton] = []

    private let lightFeedback = UIImpactFeedbackGenerator(style: .light)

    // Exact Sorani Kurdish layout matching reference
    private let row1Letters = ["ق", "و", "ە", "ر", "ت", "ی", "ئ", "ح", "ۆ", "پ"]
    private let row2Letters = ["ا", "س", "د", "ف", "گ", "ھ", "ژ", "ک", "ل"]
    private let row3Letters = ["ز", "خ", "ج", "ڤ", "ب", "ن", "م"]

    private let row1Shifted = ["ض", "وو", "ئ", "ڕ", "ط", "ێ", "ء", "ع", "ۆ", "ڤ"]
    private let row2Shifted = ["آ", "ش", "ذ", "غ", "گ", "ه", "ژ", "ک", "ڵ"]
    private let row3Shifted = ["ز", "خ", "چ", "ث", "پ", "ن", "ئ"]

    private let numbersRow = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"]
    private let numbersPageRow1 = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"]
    private let numbersPageRow2 = ["-", "/", ":", "؛", "(", ")", "د.ع", "&", "@", "\""]
    private let numbersPageRow3 = [".", "،", "؟", "!", "'"]

    private let symbolsPageRow1 = ["[", "]", "{", "}", "#", "%", "^", "*", "+", "="]
    private let symbolsPageRow2 = ["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"]
    private let symbolsPageRow3 = [".", "،", "؟", "!", "'"]

    private let commonEmojis = [
        "😂", "❤️", "😍", "🔥", "👍", "😭", "🙏", "😊", "🥰", "😘",
        "🤣", "✨", "💯", "👏", "😎", "🥳", "🤔", "😢", "😡", "💔",
        "🌹", "☀️", "🌙", "⭐", "🎉", "🎂", "☕", "🍵", "🇮🇶", "👑",
        "👀", "💪", "🤝", "✌️", "👌", "🙌", "🫶", "🤍", "🖤", "💚"
    ]

    private let longPressAlternates: [String: [String]] = [
        "ر": ["ڕ", "ر"],
        "و": ["ۆ", "وو", "و"],
        "ی": ["ێ", "ی", "ئ"],
        "ل": ["ڵ", "ل"],
        "ھ": ["ه", "ە", "ھ"],
        "ه": ["ھ", "ە", "ه"],
        "ج": ["چ", "ج"],
        "س": ["ش", "س"],
        "ح": ["خ", "ح"],
        "ع": ["غ", "ع"],
        "ز": ["ژ", "ز"],
        "ف": ["ڤ", "ف"],
        "ب": ["پ", "ب"],
        "ە": ["ھ", "ە"],
        "١": ["1", "١"], "٢": ["2", "٢"], "٣": ["3", "٣"], "٤": ["4", "٤"], "٥": ["5", "٥"],
        "٦": ["6", "٦"], "٧": ["7", "٧"], "٨": ["8", "٨"], "٩": ["9", "٩"], "٠": ["0", "٠"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        lightFeedback.prepare()
        setupContainer()
        rebuildKeyboard()
        updateSuggestions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        lightFeedback.prepare()
        rebuildKeyboard()
        updateSuggestions()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle {
            rebuildKeyboard()
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        updateSuggestions()
        updateReturnKeyAppearance()
    }

    // MARK: - Apple System Colors
    private var isDark: Bool {
        let mode = defaults.object(forKey: "keyboardTheme") as? Int ?? 0
        if mode == 1 { return false }
        if mode == 2 { return true }
        return traitCollection.userInterfaceStyle == .dark
    }

    private var keyboardBackgroundColor: UIColor {
        isDark ? UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0)
               : UIColor(red: 0.82, green: 0.83, blue: 0.86, alpha: 1.0)
    }

    private var letterKeyColor: UIColor {
        isDark ? UIColor(red: 0.27, green: 0.27, blue: 0.29, alpha: 1.0) : .white
    }

    private var specialKeyColor: UIColor {
        isDark ? UIColor(red: 0.18, green: 0.18, blue: 0.20, alpha: 1.0)
               : UIColor(red: 0.67, green: 0.69, blue: 0.74, alpha: 1.0)
    }

    private var keyShadowColor: UIColor {
        isDark ? UIColor(white: 0.0, alpha: 0.65)
               : UIColor(red: 0.53, green: 0.55, blue: 0.59, alpha: 1.0)
    }

    private var keyTextColor: UIColor {
        isDark ? .white : .black
    }

    private var dividerColor: UIColor {
        isDark ? UIColor(white: 1.0, alpha: 0.16) : UIColor(white: 0.0, alpha: 0.15)
    }

    private var returnKeyTitle: String {
        switch textDocumentProxy.returnKeyType {
        case .send: return "send"
        case .search: return "search"
        case .go: return "go"
        case .done: return "done"
        case .next: return "next"
        default: return "return"
        }
    }

    // MARK: - Layout Setup
    private func setupContainer() {
        view.backgroundColor = keyboardBackgroundColor

        mainStack.axis = .vertical
        mainStack.spacing = 8
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        topBarContainer.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.heightAnchor.constraint(equalToConstant: 36).isActive = true

        // Suggestion Bar (AI Sparkles button + 3 prediction slots)
        suggestionBar.axis = .horizontal
        suggestionBar.alignment = .center
        suggestionBar.spacing = 0
        suggestionBar.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.addSubview(suggestionBar)

        let sparkCfg = UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
        aiButton.setImage(UIImage(systemName: "sparkles", withConfiguration: sparkCfg), for: .normal)
        aiButton.tintColor = .systemIndigo
        aiButton.backgroundColor = UIColor.systemIndigo.withAlphaComponent(0.16)
        aiButton.layer.cornerRadius = 14
        aiButton.widthAnchor.constraint(equalToConstant: 34).isActive = true
        aiButton.heightAnchor.constraint(equalToConstant: 28).isActive = true
        aiButton.addTarget(self, action: #selector(toggleAIMenu), for: .touchUpInside)
        suggestionBar.addArrangedSubview(aiButton)

        for i in 0..<3 {
            let btn = UIButton(type: .system)
            btn.tag = i
            btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
            btn.backgroundColor = .clear
            btn.addTarget(self, action: #selector(suggestionTapped(_:)), for: .touchUpInside)
            suggestionButtons.append(btn)
            suggestionBar.addArrangedSubview(btn)

            if i < 2 {
                let div = UIView()
                div.backgroundColor = dividerColor
                div.translatesAutoresizingMaskIntoConstraints = false
                div.widthAnchor.constraint(equalToConstant: 0.75).isActive = true
                div.heightAnchor.constraint(equalToConstant: 18).isActive = true
                suggestionBar.addArrangedSubview(div)
            }
        }

        if suggestionButtons.count == 3 {
            suggestionButtons[1].widthAnchor.constraint(equalTo: suggestionButtons[0].widthAnchor).isActive = true
            suggestionButtons[2].widthAnchor.constraint(equalTo: suggestionButtons[0].widthAnchor).isActive = true
        }

        // AI Toolbar (hidden until ✨ is tapped)
        aiToolbar.axis = .horizontal
        aiToolbar.alignment = .center
        aiToolbar.spacing = 6
        aiToolbar.isHidden = true
        aiToolbar.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.addSubview(aiToolbar)

        let closeAI = UIButton(type: .system)
        closeAI.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeAI.tintColor = .secondaryLabel
        closeAI.widthAnchor.constraint(equalToConstant: 28).isActive = true
        closeAI.addTarget(self, action: #selector(toggleAIMenu), for: .touchUpInside)
        aiToolbar.addArrangedSubview(closeAI)

        let aiActions: [(String, SoraniAIAction)] = [
            ("✨ چاککردن", .fix),
            ("🌐 وەرگێڕان", .translate),
            ("💬 وەڵام", .reply),
            ("✍️ فەرمی", .formal)
        ]
        for (idx, item) in aiActions.enumerated() {
            let pill = UIButton(type: .system)
            pill.tag = idx
            pill.setTitle(item.0, for: .normal)
            pill.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
            pill.layer.cornerRadius = 13
            pill.addTarget(self, action: #selector(aiActionTapped(_:)), for: .touchUpInside)
            aiToolbar.addArrangedSubview(pill)
        }

        aiStatusLabel.font = .systemFont(ofSize: 13, weight: .medium)
        aiStatusLabel.textAlignment = .center
        aiStatusLabel.isHidden = true
        aiStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        topBarContainer.addSubview(aiStatusLabel)

        NSLayoutConstraint.activate([
            suggestionBar.topAnchor.constraint(equalTo: topBarContainer.topAnchor),
            suggestionBar.bottomAnchor.constraint(equalTo: topBarContainer.bottomAnchor),
            suggestionBar.leadingAnchor.constraint(equalTo: topBarContainer.leadingAnchor, constant: 4),
            suggestionBar.trailingAnchor.constraint(equalTo: topBarContainer.trailingAnchor, constant: -4),

            aiToolbar.topAnchor.constraint(equalTo: topBarContainer.topAnchor),
            aiToolbar.bottomAnchor.constraint(equalTo: topBarContainer.bottomAnchor),
            aiToolbar.leadingAnchor.constraint(equalTo: topBarContainer.leadingAnchor, constant: 4),
            aiToolbar.trailingAnchor.constraint(equalTo: topBarContainer.trailingAnchor, constant: -4),

            aiStatusLabel.centerXAnchor.constraint(equalTo: topBarContainer.centerXAnchor),
            aiStatusLabel.centerYAnchor.constraint(equalTo: topBarContainer.centerYAnchor)
        ])

        rowsStack.axis = .vertical
        rowsStack.spacing = 10
        rowsStack.distribution = .fill

        mainStack.addArrangedSubview(topBarContainer)
        mainStack.addArrangedSubview(rowsStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6)
        ])
    }

    private func rebuildKeyboard() {
        view.backgroundColor = keyboardBackgroundColor
        rowsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let showTopBar = (autocorrectEnabled || aiEnabled) && currentPage != .emoji
        topBarContainer.isHidden = !showTopBar
        aiButton.isHidden = !aiEnabled

        suggestionBar.isHidden = isAIMenuOpen || (!autocorrectEnabled && !aiEnabled)
        aiToolbar.isHidden = !isAIMenuOpen

        for btn in suggestionButtons {
            btn.setTitleColor(keyTextColor, for: .normal)
            btn.backgroundColor = .clear
            btn.isHidden = !autocorrectEnabled
        }
        for sub in suggestionBar.arrangedSubviews where sub !== aiButton && !(sub is UIButton) {
            sub.backgroundColor = dividerColor
            sub.isHidden = !autocorrectEnabled
        }
        for sub in aiToolbar.arrangedSubviews {
            if let pill = sub as? UIButton, pill.currentTitle != nil {
                pill.setTitleColor(keyTextColor, for: .normal)
                pill.backgroundColor = specialKeyColor
            }
        }
        aiStatusLabel.textColor = keyTextColor

        if showNumberRow && (currentPage == .letters || currentPage == .shiftedLetters) {
            rowsStack.addArrangedSubview(makeKeyRow(numbersRow, height: 38))
        }

        switch currentPage {
        case .letters:
            rowsStack.addArrangedSubview(makeKeyRow(row1Letters))
            rowsStack.addArrangedSubview(makePaddedRow(row2Letters, sidePadding: 15))
            rowsStack.addArrangedSubview(makeRow3(letters: row3Letters, shiftActive: false))
            rowsStack.addArrangedSubview(makeBottomRow(modeLabel: "١٢٣"))

        case .shiftedLetters:
            rowsStack.addArrangedSubview(makeKeyRow(row1Shifted))
            rowsStack.addArrangedSubview(makePaddedRow(row2Shifted, sidePadding: 15))
            rowsStack.addArrangedSubview(makeRow3(letters: row3Shifted, shiftActive: true))
            rowsStack.addArrangedSubview(makeBottomRow(modeLabel: "١٢٣"))

        case .numbers:
            rowsStack.addArrangedSubview(makeKeyRow(numbersPageRow1))
            rowsStack.addArrangedSubview(makeKeyRow(numbersPageRow2))
            rowsStack.addArrangedSubview(makeSymbolRow3(symbols: numbersPageRow3, altLabel: "#+="))
            rowsStack.addArrangedSubview(makeBottomRow(modeLabel: "کوردی"))

        case .symbols:
            rowsStack.addArrangedSubview(makeKeyRow(symbolsPageRow1))
            rowsStack.addArrangedSubview(makeKeyRow(symbolsPageRow2))
            rowsStack.addArrangedSubview(makeSymbolRow3(symbols: symbolsPageRow3, altLabel: "١٢٣"))
            rowsStack.addArrangedSubview(makeBottomRow(modeLabel: "کوردی"))

        case .emoji:
            rowsStack.addArrangedSubview(makeEmojiPanel())
            rowsStack.addArrangedSubview(makeBottomRow(modeLabel: "کوردی"))
        }
    }

    private func updateReturnKeyAppearance() {
        if currentPage != .emoji {
            rebuildKeyboard()
        }
    }

    private func makeKeyRow(_ titles: [String], height: CGFloat = 44) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.distribution = .fillEqually
        row.heightAnchor.constraint(equalToConstant: height).isActive = true
        for t in titles {
            row.addArrangedSubview(makeCharacterKey(t))
        }
        return row
    }

    private func makePaddedRow(_ titles: [String], sidePadding: CGFloat) -> UIView {
        let container = UIView()
        let row = makeKeyRow(titles)
        row.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: container.topAnchor),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: sidePadding),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -sidePadding)
        ])
        return container
    }

    private func makeRow3(letters: [String], shiftActive: Bool) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let shiftBtn = makeSpecialKey(
            symbolName: shiftActive ? "shift.fill" : "shift",
            title: nil,
            isActive: shiftActive
        )
        shiftBtn.widthAnchor.constraint(equalToConstant: 46).isActive = true
        shiftBtn.addTarget(self, action: #selector(shiftTapped), for: .touchUpInside)

        let centerStack = UIStackView()
        centerStack.axis = .horizontal
        centerStack.spacing = 6
        centerStack.distribution = .fillEqually
        for l in letters {
            centerStack.addArrangedSubview(makeCharacterKey(l))
        }

        let deleteBtn = makeSpecialKey(symbolName: "delete.left", title: nil)
        deleteBtn.widthAnchor.constraint(equalToConstant: 46).isActive = true
        deleteBtn.addTarget(self, action: #selector(deleteTouchDown), for: .touchDown)
        deleteBtn.addTarget(self, action: #selector(deleteTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        row.addArrangedSubview(shiftBtn)
        row.addArrangedSubview(centerStack)
        row.addArrangedSubview(deleteBtn)
        return row
    }

    private func makeSymbolRow3(symbols: [String], altLabel: String) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let altBtn = makeSpecialKey(symbolName: nil, title: altLabel)
        altBtn.widthAnchor.constraint(equalToConstant: 52).isActive = true
        altBtn.addTarget(self, action: #selector(altSymbolsTapped), for: .touchUpInside)

        let centerStack = UIStackView()
        centerStack.axis = .horizontal
        centerStack.spacing = 6
        centerStack.distribution = .fillEqually
        for s in symbols {
            centerStack.addArrangedSubview(makeCharacterKey(s))
        }

        let deleteBtn = makeSpecialKey(symbolName: "delete.left", title: nil)
        deleteBtn.widthAnchor.constraint(equalToConstant: 52).isActive = true
        deleteBtn.addTarget(self, action: #selector(deleteTouchDown), for: .touchDown)
        deleteBtn.addTarget(self, action: #selector(deleteTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        row.addArrangedSubview(altBtn)
        row.addArrangedSubview(centerStack)
        row.addArrangedSubview(deleteBtn)
        return row
    }

    private func makeBottomRow(modeLabel: String) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6
        row.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let modeBtn = makeSpecialKey(symbolName: nil, title: modeLabel)
        modeBtn.widthAnchor.constraint(equalToConstant: 48).isActive = true
        modeBtn.addTarget(self, action: #selector(modeTapped), for: .touchUpInside)

        let emojiBtn = makeSpecialKey(symbolName: "face.smiling", title: nil, isActive: currentPage == .emoji)
        emojiBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        emojiBtn.addTarget(self, action: #selector(emojiModeTapped), for: .touchUpInside)

        let spaceBtn = UIButton(type: .custom)
        styleKeyButton(spaceBtn, background: letterKeyColor)
        spaceBtn.setTitle("بۆشایی", for: .normal)
        spaceBtn.setTitleColor(keyTextColor, for: .normal)
        spaceBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        spaceBtn.addTarget(self, action: #selector(spaceTapped), for: .touchUpInside)

        let returnBtn = makeSpecialKey(symbolName: nil, title: returnKeyTitle)
        returnBtn.widthAnchor.constraint(equalToConstant: 82).isActive = true
        returnBtn.addTarget(self, action: #selector(returnTapped), for: .touchUpInside)

        row.addArrangedSubview(modeBtn)
        row.addArrangedSubview(emojiBtn)
        row.addArrangedSubview(spaceBtn)
        row.addArrangedSubview(returnBtn)
        return row
    }

    private func makeEmojiPanel() -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 8
        container.distribution = .fillEqually
        container.heightAnchor.constraint(equalToConstant: 152).isActive = true

        let perRow = 10
        for rowIndex in 0..<4 {
            let start = rowIndex * perRow
            let end = min(start + perRow, commonEmojis.count)
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually
            for emoji in commonEmojis[start..<end] {
                let btn = UIButton(type: .custom)
                btn.setTitle(emoji, for: .normal)
                btn.titleLabel?.font = .systemFont(ofSize: 26)
                btn.addTarget(self, action: #selector(emojiTapped(_:)), for: .touchUpInside)
                row.addArrangedSubview(btn)
            }
            container.addArrangedSubview(row)
        }
        return container
    }

    private func makeCharacterKey(_ title: String) -> UIButton {
        let btn = UIButton(type: .custom)
        styleKeyButton(btn, background: letterKeyColor)
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(keyTextColor, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 22, weight: .regular)
        btn.addTarget(self, action: #selector(keyTouchDown(_:)), for: .touchDown)
        btn.addTarget(self, action: #selector(keyTouchUp(_:)), for: .touchUpInside)
        btn.addTarget(self, action: #selector(keyCancelled(_:)), for: [.touchUpOutside, .touchCancel])

        if longPressAlternates[title] != nil {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(keyLongPressed(_:)))
            lp.minimumPressDuration = 0.35
            btn.addGestureRecognizer(lp)
        }
        return btn
    }

    private func makeSpecialKey(symbolName: String?, title: String?, isActive: Bool = false) -> UIButton {
        let btn = UIButton(type: .custom)
        let bg = isActive ? letterKeyColor : specialKeyColor
        styleKeyButton(btn, background: bg)
        if let symbolName = symbolName {
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            btn.setImage(UIImage(systemName: symbolName, withConfiguration: config), for: .normal)
            btn.tintColor = keyTextColor
        }
        if let title = title {
            btn.setTitle(title, for: .normal)
            btn.setTitleColor(keyTextColor, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        }
        return btn
    }

    private func styleKeyButton(_ btn: UIButton, background: UIColor) {
        btn.backgroundColor = background
        btn.layer.cornerRadius = 8.5
        btn.layer.shadowColor = keyShadowColor.cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 1)
        btn.layer.shadowOpacity = 1.0
        btn.layer.shadowRadius = 0
    }

    // MARK: - Sounds & Haptics
    private func playAppleKeyClick() {
        if soundEnabled {
            UIDevice.current.playInputClick()
        }
        if hapticEnabled {
            lightFeedback.impactOccurred(intensity: 0.55)
            lightFeedback.prepare()
        }
    }

    // MARK: - AI Actions
    @objc private func toggleAIMenu() {
        playAppleKeyClick()
        isAIMenuOpen.toggle()
        rebuildKeyboard()
    }

    @objc private func aiActionTapped(_ sender: UIButton) {
        playAppleKeyClick()
        let actions: [SoraniAIAction] = [.fix, .translate, .reply, .formal]
        guard sender.tag < actions.count else { return }
        let action = actions[sender.tag]
        let existingText = textDocumentProxy.documentContextBeforeInput ?? ""

        aiToolbar.isHidden = true
        aiStatusLabel.text = "✨ کاردەکات..."
        aiStatusLabel.isHidden = false

        SoraniAIClient.shared.perform(action: action, text: existingText) { [weak self] result in
            guard let self = self else { return }
            self.aiStatusLabel.isHidden = true
            switch result {
            case .success(let output):
                if action != .reply && !existingText.isEmpty {
                    for _ in 0..<existingText.count {
                        self.textDocumentProxy.deleteBackward()
                    }
                } else if action == .reply && !existingText.isEmpty && !existingText.hasSuffix(" ") {
                    self.textDocumentProxy.insertText("\n")
                }
                self.textDocumentProxy.insertText(output)
                self.isAIMenuOpen = false
                self.rebuildKeyboard()
                self.updateSuggestions()
            case .failure(let err):
                self.aiStatusLabel.text = err.message
                self.aiStatusLabel.isHidden = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    self.aiStatusLabel.isHidden = true
                    self.aiToolbar.isHidden = !self.isAIMenuOpen
                }
            }
        }
    }

    // MARK: - Key Actions
    @objc private func keyTouchDown(_ sender: UIButton) {
        playAppleKeyClick()
        sender.backgroundColor = isDark ? UIColor(white: 0.38, alpha: 1.0) : UIColor(white: 0.88, alpha: 1.0)
        showKeyPreview(for: sender)
    }

    @objc private func keyTouchUp(_ sender: UIButton) {
        sender.backgroundColor = letterKeyColor
        hideKeyPreview()
        guard let title = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(title)
        if currentPage == .shiftedLetters {
            currentPage = .letters
            rebuildKeyboard()
        }
        updateSuggestions()
    }

    @objc private func keyCancelled(_ sender: UIButton) {
        sender.backgroundColor = letterKeyColor
        hideKeyPreview()
    }

    @objc private func emojiTapped(_ sender: UIButton) {
        playAppleKeyClick()
        guard let emoji = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(emoji)
    }

    @objc private func keyLongPressed(_ gesture: UILongPressGestureRecognizer) {
        guard let btn = gesture.view as? UIButton,
              let key = btn.title(for: .normal),
              let alternates = longPressAlternates[key] else { return }

        if gesture.state == .began {
            hideKeyPreview()
            showAlternatesPopup(for: btn, options: alternates)
        } else if gesture.state == .changed {
            let pt = gesture.location(in: alternatesPopup)
            for altBtn in activeAlternateButtons {
                let isSelected = altBtn.frame.contains(pt)
                altBtn.backgroundColor = isSelected ? .systemBlue : .clear
                altBtn.setTitleColor(isSelected ? .white : keyTextColor, for: .normal)
            }
        } else if gesture.state == .ended {
            let pt = gesture.location(in: alternatesPopup)
            var chosen = alternates.first
            for altBtn in activeAlternateButtons where altBtn.frame.contains(pt) {
                chosen = altBtn.title(for: .normal)
                break
            }
            if let chosen = chosen {
                textDocumentProxy.insertText(chosen)
                updateSuggestions()
            }
            hideAlternatesPopup()
        } else if gesture.state == .cancelled || gesture.state == .failed {
            hideAlternatesPopup()
        }
    }

    @objc private func shiftTapped() {
        playAppleKeyClick()
        currentPage = (currentPage == .shiftedLetters) ? .letters : .shiftedLetters
        rebuildKeyboard()
    }

    @objc private func modeTapped() {
        playAppleKeyClick()
        currentPage = (currentPage == .letters || currentPage == .shiftedLetters) ? .numbers : .letters
        rebuildKeyboard()
    }

    @objc private func emojiModeTapped() {
        playAppleKeyClick()
        isAIMenuOpen = false
        currentPage = (currentPage == .emoji) ? .letters : .emoji
        rebuildKeyboard()
    }

    @objc private func altSymbolsTapped() {
        playAppleKeyClick()
        currentPage = (currentPage == .numbers) ? .symbols : .numbers
        rebuildKeyboard()
    }

    @objc private func spaceTapped() {
        playAppleKeyClick()
        let prev = previousWordBeforeCurrent()
        if autocorrectEnabled, let word = currentWordBeforeCursor(),
           let corrected = SoraniAutocorrect.shared.bestAutocorrection(for: word) {
            replaceCurrentWord(with: corrected)
            SoraniAutocorrect.shared.recordWord(corrected, previousWord: prev)
        } else if let word = currentWordBeforeCursor() {
            SoraniAutocorrect.shared.recordWord(word, previousWord: prev)
        }
        textDocumentProxy.insertText(" ")
        updateSuggestions()
    }

    @objc private func returnTapped() {
        playAppleKeyClick()
        if let word = currentWordBeforeCursor() {
            SoraniAutocorrect.shared.recordWord(word, previousWord: previousWordBeforeCurrent())
        }
        textDocumentProxy.insertText("\n")
        updateSuggestions()
    }

    @objc private func deleteTouchDown() {
        playAppleKeyClick()
        performDelete()
        deleteTimer?.invalidate()
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.performDelete()
        }
    }

    @objc private func deleteTouchUp() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }

    private func performDelete() {
        textDocumentProxy.deleteBackward()
        updateSuggestions()
    }

    @objc private func suggestionTapped(_ sender: UIButton) {
        guard let title = sender.title(for: .normal), !title.isEmpty else { return }
        playAppleKeyClick()
        let prev = previousWordBeforeCurrent()
        replaceCurrentWord(with: title)
        textDocumentProxy.insertText(" ")
        SoraniAutocorrect.shared.recordWord(title, previousWord: prev)
        updateSuggestions()
    }

    // MARK: - Word & Suggestions Helpers
    private func currentWordBeforeCursor() -> String? {
        guard let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty else { return nil }
        let separators = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
        var chars: [Character] = []
        for ch in before.reversed() {
            if let scalar = ch.unicodeScalars.first, separators.contains(scalar) {
                break
            }
            chars.append(ch)
        }
        let word = String(chars.reversed())
        return word.isEmpty ? nil : word
    }

    private func previousWordBeforeCurrent() -> String? {
        guard let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty else { return nil }
        let words = before
            .components(separatedBy: CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters))
            .filter { !$0.isEmpty }
        if before.last?.isWhitespace == true {
            return words.last
        }
        return words.count >= 2 ? words[words.count - 2] : nil
    }

    private func replaceCurrentWord(with replacement: String) {
        if let existing = currentWordBeforeCursor() {
            for _ in 0..<existing.count {
                textDocumentProxy.deleteBackward()
            }
        }
        textDocumentProxy.insertText(replacement)
    }

    private func updateSuggestions() {
        guard autocorrectEnabled else { return }
        let word = currentWordBeforeCursor() ?? ""
        let prev = previousWordBeforeCurrent()
        let list = SoraniAutocorrect.shared.suggestions(for: word, previousWord: prev, limit: 3)
        for i in 0..<suggestionButtons.count {
            let title = i < list.count ? list[i] : ""
            suggestionButtons[i].setTitle(title, for: .normal)
            suggestionButtons[i].isEnabled = !title.isEmpty
        }
    }

    // MARK: - Key Preview & Alternates Popup
    private func showKeyPreview(for button: UIButton) {
        hideKeyPreview()
        guard let title = button.title(for: .normal) else { return }

        let frameInView = button.convert(button.bounds, to: view)
        let previewW = max(frameInView.width + 16, 48)
        let previewH: CGFloat = 54
        let clampedX = min(max(frameInView.midX - previewW / 2, 4), view.bounds.width - previewW - 4)
        let preview = UIView(frame: CGRect(
            x: clampedX,
            y: frameInView.minY - previewH - 4,
            width: previewW,
            height: previewH
        ))
        preview.backgroundColor = letterKeyColor
        preview.layer.cornerRadius = 10
        preview.layer.shadowColor = UIColor.black.cgColor
        preview.layer.shadowOpacity = 0.25
        preview.layer.shadowOffset = CGSize(width: 0, height: 2)
        preview.layer.shadowRadius = 4

        let lbl = UILabel(frame: preview.bounds)
        lbl.text = title
        lbl.textColor = keyTextColor
        lbl.textAlignment = .center
        lbl.font = .systemFont(ofSize: 30, weight: .regular)
        preview.addSubview(lbl)

        view.addSubview(preview)
        keyPreviewView = preview
    }

    private func hideKeyPreview() {
        keyPreviewView?.removeFromSuperview()
        keyPreviewView = nil
    }

    private func showAlternatesPopup(for button: UIButton, options: [String]) {
        hideAlternatesPopup()
        let frameInView = button.convert(button.bounds, to: view)
        let itemW: CGFloat = 38
        let popupW = CGFloat(options.count) * itemW + 8
        let popupH: CGFloat = 46

        let x = min(max(frameInView.midX - popupW / 2, 4), view.bounds.width - popupW - 4)
        let popup = UIView(frame: CGRect(x: x, y: frameInView.minY - popupH - 6, width: popupW, height: popupH))
        popup.backgroundColor = letterKeyColor
        popup.layer.cornerRadius = 10
        popup.layer.shadowColor = UIColor.black.cgColor
        popup.layer.shadowOpacity = 0.3
        popup.layer.shadowOffset = CGSize(width: 0, height: 3)
        popup.layer.shadowRadius = 6

        var btns: [UIButton] = []
        for (idx, opt) in options.enumerated() {
            let b = UIButton(type: .system)
            b.frame = CGRect(x: 4 + CGFloat(idx) * itemW, y: 4, width: itemW, height: popupH - 8)
            b.setTitle(opt, for: .normal)
            b.titleLabel?.font = .systemFont(ofSize: 22)
            b.layer.cornerRadius = 6
            b.backgroundColor = idx == 0 ? .systemBlue : .clear
            b.setTitleColor(idx == 0 ? .white : keyTextColor, for: .normal)
            popup.addSubview(b)
            btns.append(b)
        }

        view.addSubview(popup)
        alternatesPopup = popup
        activeAlternateButtons = btns
    }

    private func hideAlternatesPopup() {
        alternatesPopup?.removeFromSuperview()
        alternatesPopup = nil
        activeAlternateButtons.removeAll()
    }
}

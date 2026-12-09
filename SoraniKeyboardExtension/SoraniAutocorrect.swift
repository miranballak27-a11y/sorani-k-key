import Foundation

final class SoraniAutocorrect {
    static let shared = SoraniAutocorrect()

    private let dictionary: [String] = [
        // Common pronouns, particles, conjunctions & greetings
        "سڵاو", "چۆنیت", "باشم", "سوپاس", "بەخێربێیت", "خواحافیز", "ئێستا", "ئەمڕۆ", "سبەی", "دوێنێ",
        "من", "تۆ", "ئەو", "ئێمە", "ئێوە", "ئەوان", "هی", "بۆ", "لە", "بە", "لەگەڵ", "بەڵام", "چونکە",
        "یان", "وە", "هەر", "زۆر", "کەم", "باش", "خراپ", "جوان", "نوێ", "کۆن", "گەورە", "بچووک",
        "بەڵێ", "نەخێر", "تکایە", "ببورە", "کێشە", "نییە", "هەیە", "بوو", "بێت", "دەبێت", "نابێت",
        "دەکەم", "دەکەیت", "دەکات", "دەکەین", "دەچم", "دەچێت", "دێم", "دێت", "دەڵێم", "دەڵێت",
        "دەزانم", "نازانم", "دەمەوێت", "نامەوێت", "دەتوانم", "ناتوانم", "هاتم", "چووم", "کردم", "وتم",
        "کورد", "کوردستان", "کوردی", "سۆرانی", "هەولێر", "سلێمانی", "دهۆک", "کەرکوک", "هەڵەبجە",
        "ڕانیە", "کۆیە", "سۆران", "زاخۆ", "ئاکرێ", "کەلار", "چەمچەماڵ", "پێنجوێن", "مەهاباد", "سنە",
        // Everyday nouns & verbs
        "ماڵ", "ماڵەوە", "کار", "قوتابخانە", "زانکۆ", "کتێب", "قەڵەم", "مۆبایل", "کۆمپیوتەر", "ئینتەرنێت",
        "نامە", "وێنە", "ڤیدیۆ", "دەنگ", "گۆرانی", "ئاو", "نان", "چا", "قاوە", "خواردن", "شەو", "ڕۆژ",
        "بەیانی", "ئێوارە", "نیوەڕۆ", "کات", "کاتژمێر", "خولەک", "هەفتە", "مانگ", "ساڵ", "تەمەن",
        "ناو", "ناوت", "ناوم", "چییە", "کێ", "کوێ", "کەی", "چۆن", "بۆچی", "چەند", "کام",
        "هاوڕێ", "دایک", "باوک", "برا", "خوشک", "کوڕ", "کچ", "منداڵ", "خێزان", "خۆشەویست", "خۆشمدەوێیت",
        "دڵ", "چاو", "دەست", "سەر", "ڕێگا", "شار", "گوند", "شاخ", "باران", "بەفر", "خۆر", "مانگەشەو",
        "پارە", "بازاڕ", "دوکان", "ئۆتۆمبێل", "فڕۆکە", "سەفەر", "پشوو", "جەژن", "نەورۆز", "پیرۆزە",
        "تەندروستی", "نەخۆش", "دکتۆر", "دەرمان", "خەوتن", "خەو", "هەستام", "گەیشتم", "چاوەڕێم",
        "ئامادەم", "تەواو", "ڕاستە", "هەڵەیە", "دڵنیام", "پێموایە", "بەڕاستی", "هەروەها", "لەبەر",
        "دوای", "پێش", "لەناو", "لەسەر", "لەژێر", "بەردەم", "پشت", "تەنیشت", "دوور", "نزیک",
        "یەک", "دوو", "سێ", "چوار", "پێنج", "شەش", "حەوت", "هەشت", "نۆ", "دە", "سەد", "هەزار",
        "شەممە", "یەکشەممە", "دووشەممە", "سێشەممە", "چوارشەممە", "پێنجشەممە", "هەینی",
        "پرسیار", "وەڵام", "بیرۆکە", "زانیاری", "هەواڵ", "بەرنامە", "ئەپ", "کیبۆرد", "تایبەت", "سەرکەوتن",
        "گەڕان", "نووسین", "خوێندنەوە", "ناردن", "وەرگرتن", "دروستکردن", "گۆڕین", "سڕینەوە", "پاشەکەوت"
    ]

    private var userWords: [String: Int] = [:]

    func normalize(_ word: String) -> String {
        var out = ""
        for ch in word {
            switch ch {
            case "ي", "ى": out.append("ی")
            case "ك": out.append("ک")
            case "ة": out.append("ە")
            case "ه": out.append("ه")
            default: out.append(ch)
            }
        }
        return out
    }

    func recordWord(_ word: String) {
        let cleaned = normalize(word.trimmingCharacters(in: .whitespacesAndNewlines))
        guard cleaned.count >= 2 else { return }
        userWords[cleaned, default: 0] += 1
    }

    func suggestions(for prefix: String, limit: Int = 3) -> [String] {
        let query = normalize(prefix)
        guard !query.isEmpty else {
            return ["سڵاو", "چۆنیت", "سوپاس"]
        }

        var results: [String] = []
        if query != prefix {
            results.append(query)
        }

        // 1. Exact or prefix matches from user-learned words
        let learnedMatches = userWords.keys
            .filter { $0.hasPrefix(query) }
            .sorted { (userWords[$0] ?? 0) > (userWords[$1] ?? 0) }
        for w in learnedMatches where !results.contains(w) {
            results.append(w)
            if results.count >= limit { return results }
        }

        // 2. Prefix matches from built-in Sorani dictionary
        for w in dictionary where w.hasPrefix(query) && !results.contains(w) {
            results.append(w)
            if results.count >= limit { return results }
        }

        // 3. Edit-distance 1 fuzzy matches for autocorrect
        if query.count >= 3 {
            for w in dictionary where abs(w.count - query.count) <= 1 && !results.contains(w) {
                if editDistance(query, w) <= 1 {
                    results.append(w)
                    if results.count >= limit { return results }
                }
            }
        }

        return Array(results.prefix(limit))
    }

    func bestAutocorrection(for word: String) -> String? {
        let normalized = normalize(word)
        if dictionary.contains(normalized) || userWords[normalized] != nil {
            return normalized != word ? normalized : nil
        }
        guard normalized.count >= 3 else {
            return normalized != word ? normalized : nil
        }

        var best: String?
        var bestDist = Int.max
        for candidate in dictionary where abs(candidate.count - normalized.count) <= 1 {
            let d = editDistance(normalized, candidate)
            if d == 1 && d < bestDist {
                bestDist = d
                best = candidate
            }
        }
        return best ?? (normalized != word ? normalized : nil)
    }

    private func editDistance(_ a: String, _ b: String) -> Int {
        let s = Array(a)
        let t = Array(b)
        let n = s.count
        let m = t.count
        if n == 0 { return m }
        if m == 0 { return n }

        var dp = Array(0...m)
        for i in 1...n {
            var prev = dp[0]
            dp[0] = i
            for j in 1...m {
                let temp = dp[j]
                if s[i - 1] == t[j - 1] {
                    dp[j] = prev
                } else {
                    dp[j] = min(prev, dp[j], dp[j - 1]) + 1
                }
                prev = temp
            }
        }
        return dp[m]
    }
}

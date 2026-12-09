import Foundation

enum SoraniAIAction: String {
    case fix = "fix"
    case translate = "translate"
    case reply = "reply"
    case formal = "formal"
}

struct SoraniAIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

final class SoraniAIClient {
    static let shared = SoraniAIClient()

    private let defaults = UserDefaults(suiteName: "group.com.sorani.keyboard") ?? .standard

    var isAIEnabled: Bool {
        defaults.object(forKey: "aiEnabled") as? Bool ?? true
    }

    private var providerIndex: Int {
        defaults.object(forKey: "aiProvider") as? Int ?? 0 // 0 = Gemini, 1 = OpenAI
    }

    private var apiKey: String {
        (defaults.string(forKey: "aiApiKey") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func perform(action: SoraniAIAction, text: String, completion: @escaping (Result<String, SoraniAIError>) -> Void) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Offline instant fix works even without an API key
        if action == .fix && apiKey.isEmpty {
            let polished = SoraniAutocorrect.shared.polishTextOffline(trimmed)
            completion(.success(polished.isEmpty ? "سڵاو، چۆنیت؟" : polished))
            return
        }

        if apiKey.isEmpty {
            // Provide smart offline Sorani templates if no API key is configured
            switch action {
            case .reply:
                completion(.success("سڵاو، باشم سوپاس. تۆ چۆنیت؟"))
            case .formal:
                let base = SoraniAutocorrect.shared.polishTextOffline(trimmed)
                completion(.success(base.isEmpty ? "سڵاو و ڕێز، هیوادارم تەندروست و سەرکەوتوو بن." : "سڵاو و ڕێز، \(base)"))
            case .translate, .fix:
                completion(.failure(SoraniAIError(message: "Add a free Gemini or OpenAI key in KurdKey app")))
            }
            return
        }

        let prompt: String
        switch action {
        case .fix:
            prompt = "Fix spelling, Sorani Kurdish letters (ی, ک, ە, ڕ, ڵ, ۆ, ێ), and grammar of this text. Return ONLY the corrected text with no explanation:\n\(trimmed)"
        case .translate:
            prompt = "If this text is Sorani Kurdish, translate it to natural English. If it is English or another language, translate it to natural Sorani Kurdish (Arabic script). Return ONLY the translation:\n\(trimmed)"
        case .reply:
            prompt = "Write a short, natural Sorani Kurdish reply to this message (or a friendly Sorani greeting if empty). Return ONLY the reply:\n\(trimmed)"
        case .formal:
            prompt = "Rewrite this Sorani Kurdish text in a polite, formal tone. Return ONLY the rewritten text:\n\(trimmed)"
        }

        if providerIndex == 0 {
            callGemini(prompt: prompt, key: apiKey, completion: completion)
        } else {
            callOpenAI(prompt: prompt, key: apiKey, completion: completion)
        }
    }

    private func callGemini(prompt: String, key: String, completion: @escaping (Result<String, SoraniAIError>) -> Void) {
        let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(encodedKey)") else {
            completion(.failure(SoraniAIError(message: "Invalid Gemini URL")))
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 15
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]]
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: req) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: error.localizedDescription))) }
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: "Empty response (check Allow Full Access)"))) }
                return
            }
            if let errObj = json["error"] as? [String: Any], let msg = errObj["message"] as? String {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: msg))) }
                return
            }
            guard let candidates = json["candidates"] as? [[String: Any]],
                  let content = candidates.first?["content"] as? [String: Any],
                  let parts = content["parts"] as? [[String: Any]],
                  let reply = parts.first?["text"] as? String else {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: "AI response error"))) }
                return
            }
            DispatchQueue.main.async {
                completion(.success(reply.trimmingCharacters(in: .whitespacesAndNewlines)))
            }
        }.resume()
    }

    private func callOpenAI(prompt: String, key: String, completion: @escaping (Result<String, SoraniAIError>) -> Void) {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            completion(.failure(SoraniAIError(message: "Invalid OpenAI URL")))
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 15
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [["role": "user", "content": prompt]],
            "temperature": 0.4
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: req) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: error.localizedDescription))) }
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let msg = choices.first?["message"] as? [String: Any],
                  let reply = msg["content"] as? String else {
                DispatchQueue.main.async { completion(.failure(SoraniAIError(message: "AI response error"))) }
                return
            }
            DispatchQueue.main.async {
                completion(.success(reply.trimmingCharacters(in: .whitespacesAndNewlines)))
            }
        }.resume()
    }
}

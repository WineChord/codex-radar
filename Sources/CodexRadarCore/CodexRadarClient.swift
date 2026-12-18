import Foundation

public struct CodexRadarClient {
    public enum ClientError: LocalizedError {
        case invalidStatus(Int)
        case homepageFallbackUnavailable

        public var errorDescription: String? {
            switch self {
            case .invalidStatus(let statusCode):
                return "CodexRadar returned HTTP \(statusCode)"
            case .homepageFallbackUnavailable:
                return "CodexRadar homepage did not include a readable Model IQ signal"
            }
        }
    }

    private let baseURL: URL
    private let radarInsightsURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(
        baseURL: URL = AppConstants.codexRadarBaseURL,
        radarInsightsURL: URL = AppConstants.radarInsightsURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.radarInsightsURL = radarInsightsURL
        self.session = session
        self.decoder = JSONDecoder()
    }

    public func fetchCurrent() async throws -> RadarCurrent {
        let data = try await fetchData(AppConstants.currentPath)
        let current: RadarCurrent
        do {
            let decoded = try decoder.decode(RadarCurrent.self, from: data)
            guard decoded.modelIQ?.latest?.iqScore == nil || decoded.resetJudgement == nil || decoded.communityKnowledge == nil || decoded.siteAnnouncement == nil
                || (decoded.fastRadar?.summary.isEmpty ?? true)
                || (decoded.fastRadar?.rows.isEmpty ?? true),
                  let homepageHTML = try? await fetchHomepageHTML(),
                  let supplemented = try? Self.currentByMergingHomepageSignals(decoded, html: homepageHTML) else {
                current = decoded
                return await currentByMergingOptionalSources(current)
            }
            current = supplemented
        } catch {
            guard let html = String(data: data, encoding: .utf8),
                  html.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("<") else {
                throw error
            }
            let intelligenceEfficiency = try? await fetchIntelligenceEfficiency()
            let fallback = try Self.currentFromHomepageHTML(
                html,
                intelligenceEfficiency: intelligenceEfficiency
            )
            return await currentByMergingOptionalSources(fallback)
        }
        return await currentByMergingOptionalSources(current)
    }

    private func currentByMergingOptionalSources(_ current: RadarCurrent) async -> RadarCurrent {
        let enriched = await currentByMergingIntelligenceEfficiency(current)
        // Community cards moved off the homepage. An unavailable directory must
        // not discard independent quota, IQ, or radar readings.
        guard enriched.communityKnowledges.isEmpty,
              enriched.communityKnowledge == nil,
              let data = try? await fetchData("community/"),
              let html = String(data: data, encoding: .utf8) else {
            return enriched
        }
        return (try? Self.currentByMergingCommunityKnowledge(enriched, html: html)) ?? enriched
    }

    static func currentByMergingCommunityKnowledge(_ current: RadarCurrent, html: String) throws -> RadarCurrent {
        let cards = parseHomepageCommunityKnowledges(html: html)
        guard !cards.isEmpty else { return current }
        let data = try JSONSerialization.data(withJSONObject: cards)
        let knowledge = try JSONDecoder().decode([CommunityKnowledge].self, from: data)
        return current.withSignals(communityKnowledge: knowledge.first, communityKnowledges: knowledge)
    }

    public func fetchModelRatings() async throws -> ModelRatingsEnvelope {
        try await fetchJSON(AppConstants.modelRatingsPath, as: ModelRatingsEnvelope.self)
    }

    public func fetchRadarInsights() async throws -> RadarInsightsEnvelope {
        var request = URLRequest(url: radarInsightsURL)
        request.cachePolicy = .useProtocolCachePolicy
        request.httpShouldHandleCookies = false
        request.timeoutInterval = TimeInterval(
            AppConstants.requestTimeoutSeconds
        )
        let (data, response) = try await withTimeout(
            seconds: AppConstants.requestTimeoutSeconds
        ) {
            try await session.data(for: request)
        }
        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            throw ClientError.invalidStatus(httpResponse.statusCode)
        }
        return try decoder.decode(RadarInsightsEnvelope.self, from: data)
    }

    private func fetchJSON<T: Decodable>(_ path: String, as type: T.Type) async throws -> T {
        let data = try await fetchData(path)
        return try decoder.decode(T.self, from: data)
    }

    private func fetchData(_ path: String) async throws -> Data {
        let url = path.isEmpty ? baseURL : baseURL.appending(path: path)
        let (data, response) = try await withTimeout(seconds: AppConstants.requestTimeoutSeconds) {
            try await session.data(from: url)
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            return data
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw ClientError.invalidStatus(httpResponse.statusCode)
        }
        return data
    }

    private func fetchHomepageHTML() async throws -> String {
        let data = try await fetchData("")
        guard let html = String(data: data, encoding: .utf8) else {
            throw ClientError.homepageFallbackUnavailable
        }
        return html
    }

    private func fetchIntelligenceEfficiency() async throws -> IntelligenceEfficiencyEnvelope {
        try await fetchJSON(
            AppConstants.intelligenceEfficiencyPath,
            as: IntelligenceEfficiencyEnvelope.self
        )
    }

    private func currentByMergingIntelligenceEfficiency(_ current: RadarCurrent) async -> RadarCurrent {
        guard let intelligenceEfficiency = try? await fetchIntelligenceEfficiency() else {
            return current
        }
        let modelIQ = current.modelIQ?.merging(intelligenceEfficiency: intelligenceEfficiency)
            ?? ModelIQEnvelope(intelligenceEfficiency: intelligenceEfficiency)
        guard let modelIQ else {
            return current
        }
        return current.withModelIQ(modelIQ)
    }

    private func withTimeout<T>(
        seconds: UInt64,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask {
                try await operation()
            }
            group.addTask {
                try await Task.sleep(nanoseconds: seconds * 1_000_000_000)
                throw URLError(.timedOut)
            }
            guard let value = try await group.next() else {
                throw URLError(.timedOut)
            }
            group.cancelAll()
            return value
        }
    }

    static func currentFromHomepageHTML(
        _ html: String,
        checkedAt: Date = Date(),
        intelligenceEfficiency: IntelligenceEfficiencyEnvelope? = nil
    ) throws -> RadarCurrent {
        let modelIQEnvelope: ModelIQEnvelope
        if let modelIQ = parseHomepageModelIQEnvelope(html: html, checkedAt: checkedAt) {
            let data = try JSONSerialization.data(withJSONObject: modelIQ)
            modelIQEnvelope = try JSONDecoder().decode(ModelIQEnvelope.self, from: data)
        } else if let intelligenceEfficiency,
                  let efficiencyModelIQ = ModelIQEnvelope(
                    intelligenceEfficiency: intelligenceEfficiency
                  ) {
            modelIQEnvelope = efficiencyModelIQ
        } else {
            throw ClientError.homepageFallbackUnavailable
        }
        let resetJudgement = parseHomepageResetJudgement(html: html)
        let communityKnowledges = parseHomepageCommunityKnowledges(html: html)
        let communityKnowledge = communityKnowledges.first
        let siteAnnouncement = parseHomepageSiteAnnouncement(html: html)
        let fastRadar = parseHomepageFastRadar(html: html)
        let checkedAtString = isoString(checkedAt)
        var payload: [String: Any] = [
            "schema_version": "homepage-fallback-v1",
            "checked_at": checkedAtString,
            "status": "retired",
            "window_open": false,
            "recommended_action": "wait",
            "last_window": [
                "id": "codexradar-reset-radar-retired",
                "title": "CodexRadar 已转向模型质量雷达",
                "status": "retired",
                "window_human": "无窗",
                "scope": "CodexRadar 模型质量雷达",
                "summary": "CodexRadar 已下架 reset 预测、速蹬窗口提醒和历史窗口；当前聚焦 Model IQ 与社区体感分。"
            ],
            "prediction": [
                "level": "low",
                "probability_24h": 0,
                "probability_48h": 0,
                "should_notify": false,
                "summary": "CodexRadar 已下架 reset 预测和速蹬窗口提醒；当前只保留 Model IQ 相关信号。",
                "updated_at": checkedAtString
            ]
        ]
        if let resetJudgement {
            payload["reset_judgement"] = resetJudgement
        }
        if let communityKnowledge {
            payload["community_knowledge"] = communityKnowledge
        }
        if !communityKnowledges.isEmpty {
            payload["community_knowledges"] = communityKnowledges
        }
        if let siteAnnouncement {
            payload["site_announcement"] = siteAnnouncement
        }
        if let fastRadar {
            payload["fast_radar"] = fastRadar
        }
        let data = try JSONSerialization.data(withJSONObject: payload)
        let current = try JSONDecoder().decode(RadarCurrent.self, from: data)
        return current.withModelIQ(modelIQEnvelope)
    }

    static func currentByMergingHomepageModelIQ(
        _ current: RadarCurrent,
        html: String,
        checkedAt: Date = Date()
    ) throws -> RadarCurrent {
        guard let modelIQ = parseHomepageModelIQEnvelope(html: html, checkedAt: checkedAt) else {
            throw ClientError.homepageFallbackUnavailable
        }
        let data = try JSONSerialization.data(withJSONObject: modelIQ)
        let envelope = try JSONDecoder().decode(ModelIQEnvelope.self, from: data)
        return current.withModelIQ(envelope)
    }

    static func currentByMergingHomepageSignals(
        _ current: RadarCurrent,
        html: String,
        checkedAt: Date = Date()
    ) throws -> RadarCurrent {
        var modelIQEnvelope: ModelIQEnvelope?
        if current.modelIQ?.latest?.iqScore == nil,
           let modelIQ = parseHomepageModelIQEnvelope(html: html, checkedAt: checkedAt) {
            let data = try JSONSerialization.data(withJSONObject: modelIQ)
            modelIQEnvelope = try JSONDecoder().decode(ModelIQEnvelope.self, from: data)
        }
        let resetJudgementData = parseHomepageResetJudgement(html: html)
        let communityKnowledgesData = parseHomepageCommunityKnowledges(html: html)
        let communityKnowledgeData = communityKnowledgesData.first
        let siteAnnouncementData = parseHomepageSiteAnnouncement(html: html)
        let fastRadarData = parseHomepageFastRadar(html: html)
        let resetJudgement: ResetJudgement?
        if let resetJudgementData {
            let data = try JSONSerialization.data(withJSONObject: resetJudgementData)
            resetJudgement = try JSONDecoder().decode(ResetJudgement.self, from: data)
        } else {
            resetJudgement = nil
        }
        let communityKnowledge: CommunityKnowledge?
        if let communityKnowledgeData {
            let data = try JSONSerialization.data(withJSONObject: communityKnowledgeData)
            communityKnowledge = try JSONDecoder().decode(CommunityKnowledge.self, from: data)
        } else {
            communityKnowledge = nil
        }
        let communityKnowledges: [CommunityKnowledge]
        if !communityKnowledgesData.isEmpty {
            let data = try JSONSerialization.data(withJSONObject: communityKnowledgesData)
            communityKnowledges = try JSONDecoder().decode([CommunityKnowledge].self, from: data)
        } else {
            communityKnowledges = []
        }
        let siteAnnouncement: SiteAnnouncement?
        if let siteAnnouncementData {
            let data = try JSONSerialization.data(withJSONObject: siteAnnouncementData)
            siteAnnouncement = try JSONDecoder().decode(SiteAnnouncement.self, from: data)
        } else {
            siteAnnouncement = nil
        }
        let fastRadar: FastRadar?
        if let fastRadarData {
            let data = try JSONSerialization.data(withJSONObject: fastRadarData)
            fastRadar = try JSONDecoder().decode(FastRadar.self, from: data)
        } else {
            fastRadar = nil
        }
        return current.withSignals(
            modelIQ: modelIQEnvelope,
            resetJudgement: resetJudgement,
            communityKnowledge: communityKnowledge,
            communityKnowledges: communityKnowledges.isEmpty ? nil : communityKnowledges,
            siteAnnouncement: siteAnnouncement,
            fastRadar: fastRadar
        )
    }

    private static func parseHomepageModelIQEnvelope(html: String, checkedAt: Date) -> [String: Any]? {
        if let distributed = parseDistributedHomepageModelIQEnvelope(html: html) {
            return distributed
        }

        let pattern = #"<title>\s*(?:(\d{1,2})月(\d{1,2})日|(\d{1,2})\.(\d{1,2})(?:[_-]([A-Za-z]+))?)\s+([^:]+):\s*IQ指数\s*([0-9]+(?:\.[0-9]+)?),\s*(\d+)/(\d+)(?:,\s*费用\s*\$([0-9]+(?:\.[0-9]+)?),\s*耗时\s*([0-9]+)分钟,\s*cache命中率\s*([0-9]+(?:\.[0-9]+)?)%)?"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        let matches = regex.matches(in: html, range: range)
        let year = Calendar(identifier: .gregorian).component(.year, from: checkedAt)
        let snapshots: [HomepageIQSnapshot] = matches.compactMap { match in
            let monthText = capture(match, 1, in: html).isEmpty ? capture(match, 3, in: html) : capture(match, 1, in: html)
            let dayText = capture(match, 2, in: html).isEmpty ? capture(match, 4, in: html) : capture(match, 2, in: html)
            guard match.numberOfRanges >= 10,
                  let month = Int(monthText),
                  let day = Int(dayText),
                  let score = Double(capture(match, 7, in: html)),
                  let passed = Int(capture(match, 8, in: html)),
                  let tasks = Int(capture(match, 9, in: html)) else {
                return nil
            }
            let cost = Double(capture(match, 10, in: html))
            let minutes = Int(capture(match, 11, in: html))
            let cacheHitRate = Double(capture(match, 12, in: html))
            let modelParts = capture(match, 6, in: html).split(separator: " ", omittingEmptySubsequences: true)
            let model = modelParts.first.map(String.init)
            let effort = modelParts.dropFirst().isEmpty ? nil : modelParts.dropFirst().joined(separator: " ")
            return HomepageIQSnapshot(
                month: month,
                day: day,
                phase: capture(match, 5, in: html).lowercased(),
                model: model,
                reasoningEffort: effort,
                score: score,
                passed: passed,
                tasks: tasks,
                costUSD: cost,
                wallSeconds: minutes.map { $0 * 60 },
                cacheHitRate: cacheHitRate
            )
        }
        guard let latest = snapshots.max(by: { lhs, rhs in
            lhs.sortKey < rhs.sortKey
        }) else {
            return nil
        }
        let latestByModel = Dictionary(grouping: snapshots, by: \.modelKey)
            .compactMapValues { snapshots in
                snapshots.max { $0.sortKey < $1.sortKey }
            }
        let comparisons = latestByModel
            .filter { $0.key != latest.modelKey }
            .reduce(into: [String: Any]()) { result, item in
                result[item.key] = item.value.comparisonPayload(year: year)
            }
        return [
            "updated_at": isoString(checkedAt),
            "latest": latest.snapshotPayload(year: year),
            "comparisons": comparisons
        ]
    }

    private static func parseDistributedHomepageModelIQEnvelope(html: String) -> [String: Any]? {
        guard let chart = firstCapture(
            #"<div\s+class="model-iq-chart-view"\s+data-model-iq-chart-view="iq">(.*?)</div>"#,
            in: html
        ) else {
            return nil
        }

        let circles = allMatches(
            #"<circle[^>]+data-model-key="([^"]+)"[^>]+data-model-iq-tooltip-key="iq\|([^|"]+)\|[^"]+"[^>]+aria-label="([^"]+)"[^>]*>"#,
            in: chart
        )
        let snapshots = circles.compactMap { groups -> DistributedHomepageIQSnapshot? in
            guard groups.count == 3 else {
                return nil
            }
            return DistributedHomepageIQSnapshot(
                modelKey: groups[0],
                timestamp: groups[1],
                ariaLabel: cleanHTMLText(groups[2])
            )
        }
        guard !snapshots.isEmpty else {
            return nil
        }

        let latestByModel = Dictionary(grouping: snapshots, by: \.modelKey)
            .compactMapValues { values in
                values.max { $0.timestampDate < $1.timestampDate }
            }
        let primary = latestByModel["gpt_56_sol_max"]
            ?? latestByModel.values.max { $0.timestampDate < $1.timestampDate }
        guard let primary else {
            return nil
        }

        let comparisons = latestByModel
            .filter { $0.key != primary.modelKey }
            .reduce(into: [String: Any]()) { result, item in
                result[item.key] = item.value.comparisonPayload
            }
        return [
            "updated_at": primary.timestamp,
            "latest": primary.snapshotPayload,
            "comparisons": comparisons,
            "data_source": [
                "type": "distributed_community_runs",
                "url": "https://deng.codexradar.com",
                "checked_at": primary.timestamp
            ]
        ]
    }

    private static func parseHomepageResetJudgement(html: String) -> [String: Any]? {
        guard let section = firstCapture(
            #"<section\s+class="reset-judgement"[^>]*>(.*?)</section>"#,
            in: html
        ) else {
            return nil
        }
        let title = firstCapture(#"<div\s+class="reset-judgement-head">.*?<strong>(.*?)</strong>"#, in: section)
        let updatedLabel = firstCapture(#"<h2>.*?<em>(.*?)</em>.*?</h2>"#, in: section)
        let cards = allMatches(
            #"<article\s+class="[^"]*reset-judgement-card[^"]*"[^>]*>(.*?)</article>"#,
            in: section
        ).compactMap { groups -> [String: String]? in
            guard let card = groups.first else {
                return nil
            }
            let label = cleanHTMLText(firstCapture(
                #"<span(?:\s+[^>]*)?>(.*?)</span>"#,
                in: card
            ))
            let state = cleanHTMLText(firstCapture(
                #"<em\s+class="[^"]*reset-judgement-state[^"]*"[^>]*>(.*?)</em>"#,
                in: card
            ))
            let headline = cleanHTMLText(firstCapture(
                #"<strong(?:\s+[^>]*)?>(.*?)</strong>"#,
                in: card
            ))
            let detail = cleanHTMLText(firstCapture(
                #"<p(?:\s+[^>]*)?>(.*?)</p>"#,
                in: card
            ))
            // Current cards split the state badge from the headline. Older
            // cards use the headline itself as the level, so normalize both
            // layouts into the existing level and summary fields.
            let level = state.isEmpty ? headline : state
            let summary = state.isEmpty
                ? detail
                : [headline, detail].filter { !$0.isEmpty }.joined(separator: " — ")
            guard !label.isEmpty, !level.isEmpty, !summary.isEmpty else {
                return nil
            }
            return [
                "label": label,
                "level": level,
                "summary": summary
            ]
        }
        guard !cards.isEmpty else {
            return nil
        }
        let reasons = allMatches(#"<li>(.*?)</li>"#, in: section)
            .compactMap { groups in cleanHTMLText(groups.first) }
            .filter { !$0.isEmpty }
        return [
            "updated_label": cleanHTMLText(updatedLabel),
            "title": cleanHTMLText(title),
            "cards": cards,
            "reasons": reasons
        ]
    }

    private static func parseHomepageCommunityKnowledge(html: String) -> [String: Any]? {
        parseHomepageCommunityKnowledges(html: html).first
    }

    private static func parseHomepageCommunityKnowledges(html: String) -> [[String: Any]] {
        guard let section = firstCapture(
            #"<section\s+class="community-knowledge"[^>]*>(.*?)</section>"#,
            in: html
        ) else {
            return []
        }

        return allMatches(
            #"<article\s+class="[^"]*community-knowledge-card[^"]*"[^>]*>(.*?)</article>"#,
            in: section
        ).compactMap { groups in
            guard let card = groups.first else {
                return nil
            }
            let title = cleanHTMLText(firstCapture(#"<h2>(.*?)</h2>"#, in: card))
            let guideHTML = firstCapture(
                #"<(?:code|div)[^>]*data-site-announcement-prompt[^>]*>(.*?)</(?:code|div)>"#,
                in: card
            )
            let guideText = cleanHTMLMultilineText(guideHTML)
            let imageDescription = cleanHTMLText(firstCapture(
                #"<img[^>]*\salt="([^"]+)"[^>]*>"#,
                in: guideHTML ?? card
            ))
            let cardMain = firstCapture(
                #"<div\s+class="[^"]*community-knowledge-card-main[^"]*"[^>]*>(.*?)</div>"#,
                in: card
            )
            let visibleDescription = cleanHTMLMultilineText(firstCapture(
                #"<p(?:\s+[^>]*)?>(.*?)</p>"#,
                in: cardMain ?? ""
            ))
            let prompt = [guideText, visibleDescription, imageDescription]
                .first { !$0.isEmpty } ?? ""
            guard !title.isEmpty, !prompt.isEmpty else {
                return nil
            }
            var payload = [
                "title": title,
                "prompt": prompt
            ]
            if let source = allMatches(
                #"<a\s+[^>]*href="([^"]+)"[^>]*>(.*?)</a>"#,
                in: card
            ).first,
               source.count >= 2 {
                let sourceURL = cleanHTMLText(source[0])
                if let url = URL(string: sourceURL),
                   let scheme = url.scheme?.lowercased(),
                   (scheme == "https" || scheme == "http"),
                   url.host?.isEmpty == false,
                   url.user == nil,
                   url.password == nil {
                    payload["source_url"] = sourceURL
                    let sourceLabel = cleanHTMLText(source[1])
                    if !sourceLabel.isEmpty {
                        payload["source_label"] = sourceLabel
                    }
                }
            }
            return payload
        }
    }

    private static func parseHomepageSiteAnnouncement(html: String) -> [String: Any]? {
        guard let section = firstCapture(
            #"<section\s+[^>]*class="(?:[^"]*\s)?site-announcement(?:\s[^"]*)?"[^>]*>(.*?)</section>"#,
            in: html
        ) else {
            return nil
        }

        let explicitLabel = cleanHTMLText(firstCapture(
            #"<span\s+[^>]*class="(?:[^"]*\s)?site-announcement-label(?:\s[^"]*)?"[^>]*>(.*?)</span>"#,
            in: section
        ))
        let fallbackLabel = cleanHTMLText(firstCapture(
            #"<span(?:\s+[^>]*)?>(.*?)</span>"#,
            in: section
        ))
        let label = explicitLabel.isEmpty ? fallbackLabel : explicitLabel
        let legacyUpdatedLabel = cleanHTMLText(firstCapture(
            #"<span\s+[^>]*class="(?:[^"]*\s)?site-announcement-updated(?:\s[^"]*)?"[^>]*>(.*?)</span>"#,
            in: section
        ))
        let lead = cleanHTMLText(firstCapture(
            #"<span\s+[^>]*class="(?:[^"]*\s)?site-announcement-lead(?:\s[^"]*)?"[^>]*>(.*?)</span>"#,
            in: section
        ))
        let updatedLabel = legacyUpdatedLabel.isEmpty ? lead : legacyUpdatedLabel
        let headline = cleanHTMLText(firstCapture(
            #"<strong\s+[^>]*class="(?:[^"]*\s)?site-announcement-headline(?:\s[^"]*)?"[^>]*>(.*?)</strong>"#,
            in: section
        ))
        let detail = cleanHTMLText(firstCapture(
            #"<p\s+[^>]*class="(?:[^"]*\s)?site-announcement-reset-detail(?:\s[^"]*)?"[^>]*>(.*?)</p>"#,
            in: section
        ))
        let leadParagraphs = allMatches(
            #"<p\s+[^>]*class="(?:[^"]*\s)?site-announcement-lead(?:\s[^"]*)?"[^>]*>(.*?)</p>"#,
            in: section
        ).compactMap { groups -> String? in
            let paragraph = cleanHTMLText(groups.first)
            return paragraph.isEmpty ? nil : paragraph
        }
        let legacyParagraph = firstCapture(
            #"<p(?:\s+[^>]*)?>(.*?)</p>"#,
            in: section
        )
        var legacyMessageHTML = legacyParagraph ?? ""
        legacyMessageHTML = legacyMessageHTML.replacingOccurrences(
            of: #"<a\s+[^>]*class="(?:[^"]*\s)?site-announcement-source(?:\s[^"]*)?"[^>]*>.*?</a>"#,
            with: "",
            options: .regularExpression
        )
        legacyMessageHTML = legacyMessageHTML.replacingOccurrences(
            of: #"(?:<br\s*/?>\s*)?<span\s+[^>]*class="(?:[^"]*\s)?site-announcement-updated(?:\s[^"]*)?"[^>]*>.*?</span>"#,
            with: "",
            options: .regularExpression
        )
        let message: String
        if headline.isEmpty {
            message = cleanHTMLText(legacyMessageHTML)
        } else if !detail.isEmpty {
            message = [headline, detail].joined(separator: " — ")
        } else {
            message = ([headline] + leadParagraphs).joined(separator: "\n\n")
        }
        guard !message.isEmpty else {
            return nil
        }

        var payload: [String: Any] = [
            "label": label.isEmpty ? "公告" : label,
            "message": message
        ]
        if !updatedLabel.isEmpty {
            payload["updated_label"] = updatedLabel
        }
        if let source = allMatches(
            #"<a\s+([^>]*class="[^"]*(?:site-announcement-source|pro-subscription-announcement-link)[^"]*"[^>]*)>(.*?)</a>"#,
            in: section
        ).first,
           source.count >= 2 {
            let sourceURLString = cleanHTMLText(firstCapture(
                #"href="([^"]+)""#,
                in: source[0]
            ))
            if !sourceURLString.isEmpty,
               let url = URL(
                string: sourceURLString,
                relativeTo: AppConstants.codexRadarBaseURL
            )?.absoluteURL,
               let scheme = url.scheme?.lowercased(),
               (scheme == "https" || scheme == "http"),
               url.host?.isEmpty == false,
               url.user == nil,
               url.password == nil {
                payload["source_url"] = url.absoluteString
                let sourceLabel = cleanHTMLText(source[1])
                if !sourceLabel.isEmpty {
                    payload["source_label"] = sourceLabel
                }
            }
        }
        return payload
    }

    private static func parseHomepageFastRadar(html: String) -> [String: Any]? {
        guard let section = firstBalancedSection(withClass: "fast-radar", in: html)
            ?? firstBalancedSection(withClass: "speed-radar", in: html)
            ?? firstHeadingBlock(
                containingAnyText: ["全站实时均速", "Sitewide live average speed"],
                in: html
            ) else {
            return nil
        }

        var updatedLabel = cleanHTMLText(firstCapture(#"<h2>.*?<em>(.*?)</em>.*?</h2>"#, in: section))
        var title = cleanHTMLText(firstCapture(#"<h2>(.*?)</h2>"#, in: section))
        if !updatedLabel.isEmpty {
            title = title.replacingOccurrences(of: updatedLabel, with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        var subtitle = cleanHTMLText(firstCapture(
            #"<div\s+class="fast-radar-head"[^>]*>.*?</h2>\s*</div>\s*<span>(.*?)</span>"#,
            in: section
        ))
        let metadata = allMatches(
            #"<div\s+class="(?:[^"]*\s)?fast-radar-meta(?:\s[^"]*)?"[^>]*>(.*?)</div>"#,
            in: section
        ).first.map { groups in
            allMatches(#"<span(?:\s+[^>]*)?>(.*?)</span>"#, in: groups[safe: 0] ?? "")
                .map { cleanHTMLText($0[safe: 0]) }
                .filter { !$0.isEmpty }
        } ?? []
        if updatedLabel.isEmpty {
            updatedLabel = metadata[safe: 0] ?? ""
        }
        if subtitle.isEmpty {
            subtitle = metadata[safe: 1] ?? ""
        }
        let summarySection = firstCapture(
            #"<div\s+class="fast-radar-summary"[^>]*>(.*?)</div>\s*<div\s+class="fast-radar-table""#,
            in: section
        ) ?? ""
        var summary = allMatches(
            #"<div(?:\s+[^>]*)?>\s*<span>(.*?)</span>\s*<strong>(.*?)</strong>\s*</div>"#,
            in: summarySection
        ).map { groups in
            [
                "label": cleanHTMLText(groups[safe: 0]),
                "value": cleanHTMLText(groups[safe: 1])
            ]
        }.filter { item in
            !(item["label"] ?? "").isEmpty && !(item["value"] ?? "").isEmpty
        }
        if summary.isEmpty {
            // The current site summarizes TPS by effort instead of averaging models.
            summary = allMatches(
                #"<div\s+[^>]*class="(?:[^"]*\s)?fast-simple-row(?:\s[^"]*)?"[^>]*>\s*<strong\b[^>]*>(.*?)</strong>\s*<span\b[^>]*>.*?</span>\s*<span\b[^>]*>.*?</span>\s*<strong\s+[^>]*class="(?:[^"]*\s)?fast-simple-ratio(?:\s[^"]*)?"[^>]*>(.*?)</strong>\s*</div>"#,
                in: section
            ).compactMap { groups -> [String: String]? in
                let modelHTML = (groups[safe: 0] ?? "").replacingOccurrences(
                    of: #"(?s)<small\b[^>]*>.*?</small>"#,
                    with: "",
                    options: .regularExpression
                )
                let model = cleanHTMLText(modelHTML)
                let value = cleanHTMLText(groups[safe: 1])
                guard !model.isEmpty, !value.isEmpty else { return nil }
                return ["label": "\(model) · TPS", "value": value]
            }
        }
        var rows = allMatches(
            #"<div\s+class="fast-radar-row"[^>]*>\s*<div\s+class="fast-radar-model"[^>]*>.*?<strong>(.*?)</strong></div>\s*<div\s+class="fast-radar-metric[^"]*"[^>]*data-label="([^"]+)"[^>]*>\s*<span>(.*?)</span>\s*<strong>(.*?)</strong>\s*</div>\s*<div\s+class="fast-radar-metric[^"]*"[^>]*data-label="([^"]+)"[^>]*>\s*<span>(.*?)</span>\s*<strong>(.*?)</strong>\s*</div>\s*<div\s+class="fast-radar-metric[^"]*"[^>]*data-label="([^"]+)"[^>]*>\s*<span>(.*?)</span>\s*<strong>(.*?)</strong>\s*</div>\s*</div>"#,
            in: section
        ).map { groups in
            [
                "model": cleanHTMLText(groups[safe: 0]),
                "e2e": fastRadarMetricPayload(label: groups[safe: 1], range: groups[safe: 2], value: groups[safe: 3]),
                "ttft": fastRadarMetricPayload(label: groups[safe: 4], range: groups[safe: 5], value: groups[safe: 6]),
                "tps": fastRadarMetricPayload(label: groups[safe: 7], range: groups[safe: 8], value: groups[safe: 9])
            ]
        }.filter { row in
            !(row["model"] as? String ?? "").isEmpty
        }
        if rows.isEmpty {
            rows = allMatches(
                #"<article\b[^>]*class="[^"]*\bfast-radar-card\b[^"]*"[^>]*>(.*?)</article>"#,
                in: section
            ).compactMap { groups -> [String: Any]? in
                let card = groups[safe: 0] ?? ""
                let headingHTML = firstCapture(#"<h3(?:\s+[^>]*)?>(.*?)</h3>"#, in: card) ?? ""
                let model = cleanHTMLText(
                    headingHTML
                        .replacingOccurrences(
                            of: #"(?s)<span\b[^>]*class="[^"]*\bfast-radar-new\b[^"]*"[^>]*>.*?</span>"#,
                            with: "",
                            options: .regularExpression
                        )
                        .replacingOccurrences(
                            of: #"(?s)<small\b[^>]*>.*?</small>"#,
                            with: "",
                            options: .regularExpression
                        )
                )
                guard !model.isEmpty,
                      let e2e = fastRadarCardMetric("e2e_seconds", in: card),
                      let ttft = fastRadarCardMetric("ttft_seconds", in: card),
                      let tps = fastRadarCardMetric("tps", in: card) else {
                    return nil
                }
                return ["model": model, "e2e": e2e, "ttft": ttft, "tps": tps]
            }
        }
        if rows.isEmpty {
            rows = allMatches(#"<tr\b[^>]*>(.*?)</tr>"#, in: section).compactMap { groups -> [String: Any]? in
                let rowHTML = groups[safe: 0] ?? ""
                let headerModel = cleanHTMLText(firstCapture(
                    #"<th\b[^>]*scope="row"[^>]*>(.*?)</th>"#,
                    in: rowHTML
                ))
                let cells = allMatches(#"<td\b[^>]*>(.*?)</td>"#, in: rowHTML)
                    .map { cleanHTMLText($0[safe: 0]) }
                let offset = headerModel.isEmpty ? 1 : 0
                let model = headerModel.isEmpty ? (cells[safe: 0] ?? "") : headerModel
                guard cells.count >= offset + 5,
                      !model.isEmpty,
                      let speed = cells[safe: offset + 1],
                      speed.range(
                        of: #"\btok/s\b"#,
                        options: [.regularExpression, .caseInsensitive]
                      ) != nil else {
                    return nil
                }
                return [
                    "model": model,
                    "e2e": fastRadarMetricPayload(
                        label: "Harness · 请求",
                        range: nil,
                        value: cells[safe: offset]
                    ),
                    "ttft": fastRadarMetricPayload(
                        label: "请求合计",
                        range: nil,
                        value: cells[safe: offset + 3]
                    ),
                    "tps": fastRadarMetricPayload(
                        label: "实时均速",
                        range: nil,
                        value: speed
                    )
                ]
            }
        }
        if summary.isEmpty,
           title.contains("实时均速") || title.localizedCaseInsensitiveContains("live average speed") {
            summary = rows.prefix(3).compactMap { row -> [String: String]? in
                guard let model = row["model"] as? String,
                      let metric = row["tps"] as? [String: String],
                      let value = metric["value"], !value.isEmpty else {
                    return nil
                }
                return ["label": "\(model) · TPS", "value": value]
            }
        }
        if summary.isEmpty, let firstRow = rows.first {
            summary = ["e2e", "ttft", "tps"].compactMap { key in
                guard let metric = firstRow[key] as? [String: String],
                      let label = metric["label"], !label.isEmpty,
                      let value = metric["value"], !value.isEmpty else {
                    return nil
                }
                return ["label": label, "value": value]
            }
        }
        let methodCandidates = allMatches(
            #"<details\s+[^>]*class="(?:[^"]*\s)?fast-radar-explain(?:\s[^"]*)?"[^>]*>\s*<summary(?:\s+[^>]*)?>(.*?)</summary>.*?<p(?:\s+[^>]*)?>(.*?)</p>"#,
            in: section
        )
        let preferredMethod = methodCandidates.first { groups in
            let summary = cleanHTMLText(groups[safe: 0]).lowercased()
            return summary.contains("方法") || summary.contains("method")
        }
        var method = cleanHTMLMultilineText(preferredMethod?[safe: 1])
        if method.isEmpty {
            method = cleanHTMLMultilineText(firstCapture(
                #"<(?:div|details)\s+[^>]*class="(?:[^"]*\s)?fast-radar-explain(?:\s[^"]*)?"[^>]*>.*?<p(?:\s+[^>]*)?>(.*?)</p>"#,
                in: section
            ))
        }

        if method.isEmpty {
            method = cleanHTMLMultilineText(firstCapture(
                #"<p\s+[^>]*class="(?:[^"]*\s)?fast-radar-method(?:\s[^"]*)?"[^>]*>(.*?)</p>"#,
                in: section
            ))
        }

        if method.isEmpty, let details = firstCapture(
            #"<details\s+[^>]*class="(?:[^"]*\s)?fast-method-details(?:\s[^"]*)?"[^>]*>\s*<summary(?:\s+[^>]*)?>.*?</summary>(.*?)</details>"#,
            in: section
        ) {
            method = allMatches(
                #"<div(?:\s+[^>]*)?>\s*<dt(?:\s+[^>]*)?>(.*?)</dt>\s*<dd(?:\s+[^>]*)?>(.*?)</dd>\s*</div>"#,
                in: details
            ).compactMap { groups -> String? in
                let label = cleanHTMLText(groups[safe: 0])
                let detail = cleanHTMLMultilineText(groups[safe: 1])
                guard !label.isEmpty, !detail.isEmpty else { return nil }
                return "\(label)：\(detail)"
            }.joined(separator: "\n")
        }

        if method.isEmpty {
            method = allMatches(#"<p\b[^>]*>(.*?)</p>"#, in: section)
                .map { cleanHTMLMultilineText($0[safe: 0]) }
                .first { value in
                    value.contains("最近5分钟")
                        || value.localizedCaseInsensitiveContains("last 5 minutes")
                } ?? ""
        }

        guard !summary.isEmpty || !rows.isEmpty else {
            return nil
        }

        var payload: [String: Any] = [
            "title": title.isEmpty ? "Fast 雷达" : title,
            "summary": summary,
            "rows": rows
        ]
        if !updatedLabel.isEmpty {
            payload["updated_label"] = updatedLabel
        }
        if !subtitle.isEmpty {
            payload["subtitle"] = subtitle
        }
        if !method.isEmpty {
            payload["method"] = method
        }
        return payload
    }

    private static func fastRadarMetricPayload(label: String?, range: String?, value: String?) -> [String: String] {
        [
            "label": cleanHTMLText(label),
            "range": cleanHTMLText(range),
            "value": cleanHTMLText(value)
        ]
    }

    private static func fastRadarCardMetric(_ key: String, in card: String) -> [String: String]? {
        let escapedKey = NSRegularExpression.escapedPattern(for: key)
        let pattern = #"<div\b(?=[^>]*class="[^"]*\bfast-radar-metric\b[^"]*")(?=[^>]*data-fast-metric=""#
            + escapedKey
            + #"")[^>]*>(.*?)</div>"#
        if let metric = firstCapture(pattern, in: card) {
            let payload = fastRadarMetricPayload(
                label: firstCapture(#"<dt(?:\s+[^>]*)?>(.*?)</dt>"#, in: metric),
                range: firstCapture(#"<dd\b[^>]*class="[^"]*\bfast-radar-pair\b[^"]*"[^>]*>(.*?)</dd>"#, in: metric),
                value: firstCapture(#"<dd\b[^>]*class="[^"]*\bfast-radar-change\b[^"]*"[^>]*>(.*?)</dd>"#, in: metric)
            )
            if payload.values.contains(where: { !$0.isEmpty }) {
                return payload
            }
        }

        let tierRow = allMatches(#"<tr\b[^>]*>(.*?)</tr>"#, in: card)
            .compactMap { $0[safe: 0] }
            .first { row in
                fastRadarTierValue("standard", key: escapedKey, in: row) != nil
                    || fastRadarTierValue("fast", key: escapedKey, in: row) != nil
            }
        guard let tierRow else {
            return nil
        }
        let label = cleanHTMLText(firstCapture(#"<th\b[^>]*scope="row"[^>]*>(.*?)</th>"#, in: tierRow))
        let standard = cleanHTMLText(fastRadarTierValue("standard", key: escapedKey, in: tierRow))
        let fast = cleanHTMLText(fastRadarTierValue("fast", key: escapedKey, in: tierRow))
        guard !standard.isEmpty, !fast.isEmpty else {
            return nil
        }
        return fastRadarMetricPayload(
            label: label,
            range: "\(standard) → \(fast)",
            value: fastRadarTierChange(key: key, standard: standard, fast: fast)
        )
    }

    private static func fastRadarTierValue(_ tier: String, key: String, in row: String) -> String? {
        let escapedTier = NSRegularExpression.escapedPattern(for: tier)
        return firstCapture(
            #"<td\b(?=[^>]*data-fast-tier=""#
                + escapedTier
                + #"")(?=[^>]*data-fast-metric=""#
                + key
                + #"")[^>]*>(.*?)</td>"#,
            in: row
        )
    }

    private static func fastRadarTierChange(key: String, standard: String, fast: String) -> String {
        guard let standardValue = fastRadarNumber(standard), standardValue > 0,
              let fastValue = fastRadarNumber(fast) else {
            return "不可测"
        }
        let change: Double
        if key == "tps" {
            change = (fastValue / standardValue - 1) * 100
        } else {
            change = (1 - fastValue / standardValue) * 100
        }
        if abs(change) < 0.05 {
            return "持平"
        }
        if change > 0 {
            return String(format: key == "tps" ? "提升 %.1f%%" : "缩短 %.1f%%", change)
        }
        return String(format: "慢 %.1f%%", abs(change))
    }

    private static func fastRadarNumber(_ value: String) -> Double? {
        let normalized = value.replacingOccurrences(of: ",", with: "")
        guard let match = normalized.range(
            of: #"[-+]?(?:\d+(?:\.\d*)?|\.\d+)"#,
            options: .regularExpression
        ) else {
            return nil
        }
        return Double(normalized[match])
    }

    private static func firstBalancedSection(withClass className: String, in html: String) -> String? {
        let escapedClass = NSRegularExpression.escapedPattern(for: className)
        let openingPattern = #"<section\b[^>]*class="[^"]*\b"# + escapedClass + #"\b[^"]*"[^>]*>"#
        guard let openingRegex = try? NSRegularExpression(
            pattern: openingPattern,
            options: [.caseInsensitive]
        ) else {
            return nil
        }
        let fullRange = NSRange(html.startIndex..<html.endIndex, in: html)
        guard let opening = openingRegex.firstMatch(in: html, range: fullRange),
              let tokenRegex = try? NSRegularExpression(
                pattern: #"</?section\b[^>]*>"#,
                options: [.caseInsensitive]
              ) else {
            return nil
        }
        let searchRange = NSRange(
            location: opening.range.location,
            length: fullRange.length - opening.range.location
        )
        var depth = 0
        for token in tokenRegex.matches(in: html, range: searchRange) {
            let tokenText = capture(token, 0, in: html).lowercased()
            if tokenText.hasPrefix("</") {
                depth -= 1
                if depth == 0 {
                    let innerRange = NSRange(
                        location: NSMaxRange(opening.range),
                        length: token.range.location - NSMaxRange(opening.range)
                    )
                    guard let range = Range(innerRange, in: html) else {
                        return nil
                    }
                    return String(html[range])
                }
            } else {
                depth += 1
            }
        }
        return nil
    }

    private static func firstHeadingBlock(
        containingAnyText needles: [String],
        in html: String
    ) -> String? {
        guard let headingRegex = try? NSRegularExpression(
            pattern: #"<h2\b[^>]*>(.*?)</h2>"#,
            options: [.caseInsensitive, .dotMatchesLineSeparators]
        ) else {
            return nil
        }
        let fullRange = NSRange(html.startIndex..<html.endIndex, in: html)
        let headings = headingRegex.matches(in: html, range: fullRange)
        for (index, heading) in headings.enumerated() {
            let headingText = cleanHTMLText(capture(heading, 1, in: html))
            guard needles.contains(where: {
                headingText.range(of: $0, options: .caseInsensitive) != nil
            }) else {
                continue
            }
            let blockEnd = headings[safe: index + 1]?.range.location ?? fullRange.length
            let blockRange = NSRange(
                location: heading.range.location,
                length: blockEnd - heading.range.location
            )
            guard let range = Range(blockRange, in: html) else {
                return nil
            }
            return String(html[range])
        }
        return nil
    }

    fileprivate static func modelIQStatus(_ score: Double) -> String {
        if score < 80 {
            return "red"
        }
        if score < 95 {
            return "yellow"
        }
        return "green"
    }

    private static func capture(_ match: NSTextCheckingResult, _ index: Int, in text: String) -> String {
        guard let range = Range(match.range(at: index), in: text) else {
            return ""
        }
        return String(text[range])
    }

    private static func firstCapture(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: range),
              match.numberOfRanges > 1,
              let captureRange = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return String(text[captureRange])
    }

    private static func allMatches(_ pattern: String, in text: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else {
            return []
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, range: range).map { match in
            (1..<match.numberOfRanges).map { index in
                guard let captureRange = Range(match.range(at: index), in: text) else {
                    return ""
                }
                return String(text[captureRange])
            }
        }
    }

    private static func cleanHTMLText(_ value: String?) -> String {
        guard var value else {
            return ""
        }
        value = value.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let entities = [
            "&amp;": "&",
            "&lt;": "<",
            "&gt;": ">",
            "&quot;": "\"",
            "&#39;": "'",
            "&nbsp;": " "
        ]
        for (entity, replacement) in entities {
            value = value.replacingOccurrences(of: entity, with: replacement)
        }
        return value
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func cleanHTMLMultilineText(_ value: String?) -> String {
        guard var value else {
            return ""
        }
        value = value.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let entities = [
            "&amp;": "&",
            "&lt;": "<",
            "&gt;": ">",
            "&quot;": "\"",
            "&#39;": "'",
            "&nbsp;": " "
        ]
        for (entity, replacement) in entities {
            value = value.replacingOccurrences(of: entity, with: replacement)
        }
        return value
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func isoString(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }
}

private struct HomepageIQSnapshot {
    let month: Int
    let day: Int
    let phase: String
    let model: String?
    let reasoningEffort: String?
    let score: Double
    let passed: Int
    let tasks: Int
    let costUSD: Double?
    let wallSeconds: Int?
    let cacheHitRate: Double?

    var sortKey: Int {
        month * 1_000_000 + day * 10_000 + phaseRank * 1_000 + modelPriority
    }

    var modelKey: String {
        let raw = [model, reasoningEffort]
            .compactMap { $0 }
            .joined(separator: "-")
            .lowercased()
        let slug = raw.replacingOccurrences(
            of: "[^a-z0-9]+",
            with: "_",
            options: .regularExpression
        )
        return slug.trimmingCharacters(in: CharacterSet(charactersIn: "_")).isEmpty ? "unknown" : slug
    }

    func snapshotPayload(year: Int) -> [String: Any] {
        let failed = max(0, tasks - passed)
        var payload: [String: Any] = [
            "date": dateText(year: year),
            "tasks": tasks,
            "valid_tasks": tasks,
            "passed": passed,
            "failed": failed,
            "pass_rate": tasks > 0 ? Double(passed) / Double(tasks) : 0,
            "iq_score": score,
            "score": score,
            "status": CodexRadarClient.modelIQStatus(score)
        ]
        if let wallSeconds {
            payload["wall_seconds"] = wallSeconds
            payload["wall_time_human"] = "\(wallSeconds / 60)分钟"
        }
        if let costUSD {
            payload["cost_usd"] = costUSD
        }
        if let cacheHitRate {
            let inputTokens = 1_000_000
            payload["input_tokens"] = inputTokens
            payload["cached_input_tokens"] = Int(round(Double(inputTokens) * cacheHitRate / 100))
        }
        if let model {
            payload["model"] = model
        }
        if let reasoningEffort {
            payload["reasoning_effort"] = reasoningEffort
        }
        return payload
    }

    func comparisonPayload(year: Int) -> [String: Any] {
        var payload: [String: Any] = [
            "label": modelLabel,
            "latest": snapshotPayload(year: year)
        ]
        if let model {
            payload["model"] = model
        }
        if let reasoningEffort {
            payload["reasoning_effort"] = reasoningEffort
        }
        return payload
    }

    private var phaseRank: Int {
        switch phase {
        case "pm":
            return 2
        case "am":
            return 1
        default:
            return 0
        }
    }

    private var modelPriority: Int {
        Int(modelVersion * 10) * 10 + effortPriority
    }

    private var modelVersion: Double {
        guard let model else {
            return 0
        }
        let pattern = #"(\d+(?:\.\d+)?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: model, range: NSRange(model.startIndex..<model.endIndex, in: model)),
              let range = Range(match.range(at: 1), in: model),
              let version = Double(model[range]) else {
            return 0
        }
        return version
    }

    private var effortPriority: Int {
        let effort = reasoningEffort?.lowercased() ?? ""
        if effort.contains("xhigh") {
            return 3
        }
        if effort.contains("high") {
            return 2
        }
        if effort.contains("medium") {
            return 1
        }
        return 0
    }

    private var modelLabel: String {
        let normalizedModel: String
        if let model {
            normalizedModel = model.lowercased().hasPrefix("gpt-") ? model.uppercased() : model
        } else {
            normalizedModel = "Unknown"
        }
        guard let reasoningEffort else {
            return normalizedModel
        }
        return "\(normalizedModel) \(reasoningEffort)"
    }

    private func dateText(year: Int) -> String {
        let base = String(format: "%04d-%02d-%02d", year, month, day)
        return phase.isEmpty ? base : "\(base)-\(phase)"
    }
}

private struct DistributedHomepageIQSnapshot {
    let modelKey: String
    let timestamp: String
    let label: String
    let model: String?
    let reasoningEffort: String?
    let score: Double
    let passed: Int
    let tasks: Int
    let averageCostUSD: Double
    let averageTaskMinutes: Int
    let cacheHitRate: Double

    init?(modelKey: String, timestamp: String, ariaLabel: String) {
        let pattern = #"^[^\s]+\s+(.+?):\s*IQ指数\s*([0-9]+(?:\.[0-9]+)?),\s*(\d+)/(\d+),\s*平均费用\s*\$([0-9]+(?:\.[0-9]+)?),\s*平均耗时\s*(\d+)分钟,\s*cache命中率\s*([0-9]+(?:\.[0-9]+)?)%$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(
                in: ariaLabel,
                range: NSRange(ariaLabel.startIndex..<ariaLabel.endIndex, in: ariaLabel)
              ),
              let label = Self.capture(match, 1, in: ariaLabel),
              let score = Self.capture(match, 2, in: ariaLabel).flatMap(Double.init),
              let passed = Self.capture(match, 3, in: ariaLabel).flatMap(Int.init),
              let tasks = Self.capture(match, 4, in: ariaLabel).flatMap(Int.init),
              let averageCostUSD = Self.capture(match, 5, in: ariaLabel).flatMap(Double.init),
              let averageTaskMinutes = Self.capture(match, 6, in: ariaLabel).flatMap(Int.init),
              let cacheHitRate = Self.capture(match, 7, in: ariaLabel).flatMap(Double.init) else {
            return nil
        }
        let modelParts = Self.modelParts(modelKey: modelKey)
        self.modelKey = modelKey
        self.timestamp = timestamp
        self.label = modelParts.label ?? label
        self.model = modelParts.model
        self.reasoningEffort = modelParts.effort
        self.score = score
        self.passed = passed
        self.tasks = tasks
        self.averageCostUSD = averageCostUSD
        self.averageTaskMinutes = averageTaskMinutes
        self.cacheHitRate = cacheHitRate
    }

    var timestampDate: Date {
        RadarDateParser.date(from: timestamp) ?? .distantPast
    }

    var snapshotPayload: [String: Any] {
        var payload: [String: Any] = [
            "date": timestamp,
            "label": label,
            "tasks": tasks,
            "valid_tasks": tasks,
            "passed": passed,
            "failed": max(0, tasks - passed),
            "pass_rate": tasks > 0 ? Double(passed) / Double(tasks) : 0,
            "score": score,
            "status": CodexRadarClient.modelIQStatus(score),
            "average_cost_usd": averageCostUSD,
            "average_task_seconds": Double(averageTaskMinutes * 60),
            "average_task_time_human": "\(averageTaskMinutes)分钟",
            "cost_usd_basis": "per_task_average",
            "cache_hit_rate": cacheHitRate
        ]
        if let model {
            payload["model"] = model
        }
        if let reasoningEffort {
            payload["reasoning_effort"] = reasoningEffort
        }
        return payload
    }

    var comparisonPayload: [String: Any] {
        var payload: [String: Any] = [
            "label": label,
            "latest": snapshotPayload
        ]
        if let model {
            payload["model"] = model
        }
        if let reasoningEffort {
            payload["reasoning_effort"] = reasoningEffort
        }
        return payload
    }

    private static func capture(
        _ match: NSTextCheckingResult,
        _ index: Int,
        in text: String
    ) -> String? {
        guard let range = Range(match.range(at: index), in: text) else {
            return nil
        }
        return String(text[range])
    }

    private static func modelParts(modelKey: String) -> (model: String?, effort: String?, label: String?) {
        var parts = modelKey.split(separator: "_").map(String.init)
        if parts.last == "distributed" {
            parts.removeLast()
        }
        guard parts.count >= 3,
              parts[0] == "gpt",
              parts[1].count >= 2 else {
            return (nil, nil, nil)
        }
        let version = "\(parts[1].prefix(1)).\(parts[1].dropFirst())"
        let families = Set(["sol", "terra", "luna"])
        let family = parts.count >= 4 && families.contains(parts[2]) ? parts[2] : nil
        let effortIndex = family == nil ? 2 : 3
        guard parts.indices.contains(effortIndex) else {
            return (nil, nil, nil)
        }
        let effort = parts[effortIndex]
        let model = ["gpt-\(version)", family].compactMap { $0 }.joined(separator: "-")
        let familyLabel = family.map { $0.prefix(1).uppercased() + $0.dropFirst() }
        let label = ["GPT-\(version)", familyLabel, effort].compactMap { $0 }.joined(separator: " ")
        return (model, effort, label)
    }
}

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

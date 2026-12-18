import Foundation
import XCTest
@testable import CodexRadarCore

final class LiveCodexRadarContractTests: XCTestCase {
    func testLiveCodexRadarPayloadsDecode() async throws {
        guard ProcessInfo.processInfo.environment["CODEX_RADAR_LIVE_CONTRACT_TESTS"] == "1" else {
            throw XCTSkip("Set CODEX_RADAR_LIVE_CONTRACT_TESTS=1 to check live CodexRadar payloads.")
        }

        let current = try await CodexRadarClient().fetchCurrent()
        let ratings = try await CodexRadarClient().fetchModelRatings()
        let insights: RadarInsightsEnvelope?
        do {
            insights = try await CodexRadarClient().fetchRadarInsights()
        } catch CodexRadarClient.ClientError.invalidStatus(let status)
            where [502, 503, 504].contains(status)
                && ProcessInfo.processInfo.environment["CODEX_RADAR_STRICT_INSIGHTS"] != "1" {
            // This optional source has a visible unavailable state, covered by store tests.
            // Transport errors, all other HTTP errors, and malformed successes still fail.
            print("Optional insights unavailable (HTTP \(status)); checking remaining live contracts.")
            insights = nil
        }

        XCTAssertNotNil(current.checkedAt)
        XCTAssertNotNil(current.predictionDetail?.level)
        XCTAssertNotNil(current.modelIQ?.latest?.iqScore)
        XCTAssertNotEqual(DisplayFormatters.iqScore(current.modelIQ?.latest?.iqScore), DisplayFormatters.percentPlaceholder)
        XCTAssertGreaterThanOrEqual(current.modelIQ?.latestRows.count ?? 0, 19)
        XCTAssertTrue(current.modelIQ?.latestRows.contains {
            $0.snapshot.model == "gpt-5.6-sol" && $0.snapshot.reasoningEffort == "ultra"
        } == true)
        let quotaRadar = try XCTUnwrap(current.modelIQ?.quotaRadar)
        XCTAssertTrue(
            !quotaRadar.rows.isEmpty
                || (!quotaRadar.plans.isEmpty && quotaRadar.plans.allSatisfy { !$0.rows.isEmpty })
        )
        try assertValidResetJudgementIfPresent(current.resetJudgement)
        XCTAssertNotNil(current.communityKnowledge?.prompt)
        XCTAssertGreaterThanOrEqual(current.communityKnowledges.count, 1)
        try assertValidSiteAnnouncementIfPresent(current.siteAnnouncement)
        XCTAssertGreaterThanOrEqual(current.fastRadar?.summary.count ?? 0, 1)
        XCTAssertGreaterThanOrEqual(current.fastRadar?.rows.count ?? 0, 1)
        if current.modelIQ?.latest?.costUSDBasis == "total_selected_tasks" {
            XCTAssertNotNil(current.modelIQ?.latest?.averageCostUSD)
            XCTAssertNotNil(current.modelIQ?.latest?.averageTaskSeconds)
            XCTAssertTrue(current.modelIQ?.latest?.usesPerTaskAverages == true)
        }
        if current.modelIQ?.dataSource?.isDistributedCommunityRuns == true {
            XCTAssertNotNil(current.modelIQ?.dataSource?.linkURL)
            let rows = current.modelIQ?.latestRows ?? []
            let validTasks = rows.compactMap {
                $0.snapshot.validTasks ?? $0.snapshot.tasks
            }
            XCTAssertEqual(validTasks.count, rows.count)
            XCTAssertEqual(
                current.modelIQ?.dataSource?.validCells,
                validTasks.reduce(0, +)
            )
        }
        if current.modelIQ?.comparisons.isEmpty == false {
            XCTAssertGreaterThan(current.modelIQ?.latestRows.count ?? 0, 1)
        }
        XCTAssertFalse(ratings.models.isEmpty)
        let currentRating = try XCTUnwrap(ratings.rating(for: current.modelIQ?.latest))
        if (currentRating.count ?? 0) > 0 {
            XCTAssertNotNil(currentRating.average)
        }
        if let insights {
            XCTAssertNotNil(insights.generatedAt)
            XCTAssertNotNil(insights.sourceUpdatedAt)
            XCTAssertFalse(insights.recommendations.isEmpty)
            XCTAssertTrue(
                insights.recommendations.allSatisfy {
                    !$0.validItems.isEmpty
                }
            )
            XCTAssertTrue(
                insights.degradationAlerts.validItems.allSatisfy {
                    $0.largestDrop > 0
                }
            )
            XCTAssertTrue(
                insights.degradationAlerts.validItems.allSatisfy {
                    $0.uses24HourAverageComparison
                        || $0.uses48HourAverageComparison
                }
            )
        }

        var homepageRequest = URLRequest(url: AppConstants.codexRadarBaseURL)
        homepageRequest.timeoutInterval = TimeInterval(AppConstants.requestTimeoutSeconds)
        let (homepageData, response) = try await URLSession.shared.data(for: homepageRequest)
        XCTAssertEqual((response as? HTTPURLResponse)?.statusCode, 200)
        let html = try XCTUnwrap(String(data: homepageData, encoding: .utf8))

        let intelligenceEfficiencyURL = AppConstants.codexRadarBaseURL
            .appending(path: AppConstants.intelligenceEfficiencyPath)
        var intelligenceEfficiencyRequest = URLRequest(url: intelligenceEfficiencyURL)
        intelligenceEfficiencyRequest.timeoutInterval = TimeInterval(AppConstants.requestTimeoutSeconds)
        let (intelligenceEfficiencyData, intelligenceEfficiencyResponse) =
            try await URLSession.shared.data(for: intelligenceEfficiencyRequest)
        XCTAssertEqual((intelligenceEfficiencyResponse as? HTTPURLResponse)?.statusCode, 200)
        let intelligenceEfficiency = try JSONDecoder().decode(
            IntelligenceEfficiencyEnvelope.self,
            from: intelligenceEfficiencyData
        )
        XCTAssertGreaterThanOrEqual(intelligenceEfficiency.points.count, 19)

        let homepageCurrent = try CodexRadarClient.currentFromHomepageHTML(
            html,
            intelligenceEfficiency: intelligenceEfficiency
        )
        XCTAssertNotNil(homepageCurrent.modelIQ?.latest?.averageCostUSD)
        XCTAssertNotNil(homepageCurrent.modelIQ?.latest?.averageTaskSeconds)
        XCTAssertTrue(homepageCurrent.modelIQ?.dataSource?.isDistributedCommunityRuns == true)
        XCTAssertGreaterThanOrEqual(homepageCurrent.modelIQ?.latestRows.count ?? 0, 19)
        let homepageRows = homepageCurrent.modelIQ?.latestRows ?? []
        let homepageValidTasks = homepageRows.compactMap {
            $0.snapshot.validTasks ?? $0.snapshot.tasks
        }
        XCTAssertEqual(homepageValidTasks.count, homepageRows.count)
        XCTAssertEqual(
            homepageCurrent.modelIQ?.dataSource?.validCells,
            homepageValidTasks.reduce(0, +)
        )
        try assertValidResetJudgementIfPresent(homepageCurrent.resetJudgement)
        XCTAssertEqual(
            homepageCurrent.communityKnowledges.count,
            communityKnowledgeCardCount(in: html)
        )
        if homepageCurrent.communityKnowledges.isEmpty {
            let communityURL = AppConstants.codexRadarBaseURL.appending(path: "community/")
            let (communityData, communityResponse) = try await URLSession.shared.data(from: communityURL)
            XCTAssertEqual((communityResponse as? HTTPURLResponse)?.statusCode, 200)
            let communityHTML = try XCTUnwrap(String(data: communityData, encoding: .utf8))
            let directoryCurrent = try CodexRadarClient.currentByMergingCommunityKnowledge(homepageCurrent, html: communityHTML)
            XCTAssertGreaterThan(directoryCurrent.communityKnowledges.count, 0)
            XCTAssertEqual(directoryCurrent.communityKnowledges.count, communityKnowledgeCardCount(in: communityHTML))
        }
        if containsSiteAnnouncement(in: html) {
            let announcement = try XCTUnwrap(
                homepageCurrent.siteAnnouncement
            )
            try assertValidSiteAnnouncementIfPresent(announcement)
            if html.contains("pro-subscription-announcement") {
                let message = try XCTUnwrap(announcement.message)
                let paragraphs = siteAnnouncementLeadParagraphs(in: html)
                XCTAssertFalse(paragraphs.isEmpty)
                for paragraph in paragraphs {
                    XCTAssertTrue(message.contains(paragraph))
                }
                if html.contains("pro-subscription-announcement-link") {
                    XCTAssertNotNil(announcement.sourceLinkURL)
                }
            }
        }
        XCTAssertGreaterThanOrEqual(homepageCurrent.fastRadar?.rows.count ?? 0, 1)
        if html.range(
            of: #"<(?:div|details)\b[^>]*class="[^"]*\b(?:fast-radar-explain|fast-method-details)\b[^"]*"[^>]*>"#,
            options: .regularExpression
        ) != nil || html.range(
            of: #"<p\b[^>]*class="[^"]*\bfast-radar-method\b[^"]*"[^>]*>"#,
            options: .regularExpression
        ) != nil {
            XCTAssertFalse(
                homepageCurrent.fastRadar?.method?
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty ?? true
            )
        }
    }

    private func assertValidSiteAnnouncementIfPresent(
        _ announcement: SiteAnnouncement?
    ) throws {
        guard let announcement else {
            return
        }
        let message = try XCTUnwrap(announcement.message)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertFalse(message.isEmpty)
    }

    private func assertValidResetJudgementIfPresent(
        _ judgement: ResetJudgement?
    ) throws {
        guard let judgement else {
            return
        }
        XCTAssertFalse(judgement.cards.isEmpty)
        XCTAssertTrue(judgement.cards.allSatisfy { card in
            card.label?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                && card.level?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                && card.summary?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        })
    }

    private func communityKnowledgeCardCount(in html: String) -> Int {
        let pattern = #"<article\s+class="[^"]*community-knowledge-card[^"]*"[^>]*>"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        return regex?.numberOfMatches(in: html, range: range) ?? 0
    }

    private func containsSiteAnnouncement(in html: String) -> Bool {
        let pattern = #"<section\s+[^>]*class="(?:[^"]*\s)?site-announcement(?:\s[^"]*)?"[^>]*>"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        return regex?.firstMatch(in: html, range: range) != nil
    }

    private func siteAnnouncementLeadParagraphs(in html: String) -> [String] {
        let pattern = #"<p\s+[^>]*class="(?:[^"]*\s)?site-announcement-lead(?:\s[^"]*)?"[^>]*>(.*?)</p>"#
        guard let regex = try? NSRegularExpression(
            pattern: pattern,
            options: [.dotMatchesLineSeparators]
        ) else {
            return []
        }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        return regex.matches(in: html, range: range).compactMap { match in
            guard let captureRange = Range(match.range(at: 1), in: html) else {
                return nil
            }
            var paragraph = String(html[captureRange])
                .replacingOccurrences(
                    of: #"<[^>]+>"#,
                    with: "",
                    options: .regularExpression
                )
                .replacingOccurrences(
                    of: #"\s+"#,
                    with: " ",
                    options: .regularExpression
                )
                .trimmingCharacters(in: .whitespacesAndNewlines)
            for (entity, replacement) in [
                "&amp;": "&",
                "&lt;": "<",
                "&gt;": ">",
                "&quot;": "\"",
                "&#39;": "'",
                "&nbsp;": " "
            ] {
                paragraph = paragraph.replacingOccurrences(
                    of: entity,
                    with: replacement
                )
            }
            return paragraph
        }.filter { !$0.isEmpty }
    }
}

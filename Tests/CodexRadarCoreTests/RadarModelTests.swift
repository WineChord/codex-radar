import XCTest
@testable import CodexRadarCore

final class RadarModelTests: XCTestCase {
    func testDecodesRadarInsightsWrapperAliasesAndValidItems() throws {
        let insights = try JSONDecoder().decode(
            RadarInsightsEnvelope.self,
            from: Data(
                """
                {
                  "schema": 1,
                  "generated_at": "2026-07-26T02:11:28+00:00",
                  "source_updated_at": {
                    "quality": "2026-07-26T01:58:00+00:00",
                    "cost": "2026-07-26T02:04:17.123Z"
                  },
                  "data": {
                    "station_recs": [
                      {
                        "id": "daily_development",
                        "title": "日常开发",
                        "description": "按综合成本推荐",
                        "models": [
                          {
                            "model": "gpt-5.6-sol",
                            "effort": "medium",
                            "current_iq": "93.75",
                            "average_price_usd": "3.810228",
                            "average_minutes": "15.95",
                            "trend_48h": [{"unexpected": {"shape": true}}]
                          },
                          {
                            "model": " ",
                            "effort": "high",
                            "iq": 99
                          },
                          {
                            "model": "gpt-5.6-terra",
                            "effort": "low",
                            "iq": 45,
                            "price": -1
                          }
                        ]
                      }
                    ],
                    "alerts": {
                      "rule": "只显示自身历史下降",
                      "alerts": [
                        {
                          "model": "gpt-5.6-sol",
                          "effort": "low",
                          "current_iq": 71,
                          "drop_24h": 5.3,
                          "drop48h": 8.2,
                          "trend": "ignored"
                        },
                        {
                          "model": "gpt-5.6-sol",
                          "effort": "high",
                          "iq": 91
                        },
                        {
                          "model": "gpt-5.6-terra",
                          "effort": "medium",
                          "iq": 72,
                          "drop_24h": -3,
                          "drop_48h": 5
                        }
                      ]
                    }
                  }
                }
                """.utf8
            )
        )

        XCTAssertEqual(insights.generatedAt, "2026-07-26T02:11:28+00:00")
        XCTAssertEqual(
            insights.sourceUpdatedAt,
            "2026-07-26T02:04:17.123Z"
        )
        XCTAssertEqual(insights.recommendations.count, 1)
        let group = try XCTUnwrap(insights.recommendations.first)
        XCTAssertEqual(group.key, "daily_development")
        XCTAssertEqual(group.title, "日常开发")
        XCTAssertEqual(group.rule, "按综合成本推荐")
        XCTAssertEqual(group.validItems.count, 1)
        let recommendation = try XCTUnwrap(group.validItems.first)
        XCTAssertEqual(recommendation.model, "gpt-5.6-sol")
        XCTAssertEqual(recommendation.effort, "medium")
        XCTAssertEqual(recommendation.iq, 93.75)
        XCTAssertEqual(recommendation.averageCostUSD, 3.810228)
        XCTAssertEqual(recommendation.averageDurationMinutes, 15.95)

        XCTAssertEqual(
            insights.degradationAlerts.rule,
            "只显示自身历史下降"
        )
        XCTAssertEqual(insights.degradationAlerts.validItems.count, 1)
        let alert = try XCTUnwrap(
            insights.degradationAlerts.validItems.first
        )
        XCTAssertEqual(alert.model, "gpt-5.6-sol")
        XCTAssertEqual(alert.effort, "low")
        XCTAssertEqual(alert.iq, 71)
        XCTAssertEqual(alert.from24HourHighIQ, 5.3)
        XCTAssertEqual(alert.from48HourHighIQ, 8.2)
        XCTAssertEqual(alert.preferred24HourDropIQ, 5.3)
        XCTAssertEqual(alert.preferred48HourDropIQ, 8.2)
        XCTAssertFalse(alert.uses24HourAverageComparison)
        XCTAssertFalse(alert.uses48HourAverageComparison)
        XCTAssertEqual(alert.largestDrop, 8.2)
        XCTAssertFalse(alert.largestDropUsesAverageComparison)
    }

    func testDegradationAlertsPreferAverageRelativeDrops() throws {
        let insights = try JSONDecoder().decode(
            RadarInsightsEnvelope.self,
            from: Data(
                """
                {
                  "schema": 1,
                  "recommendations": [],
                  "degradation_alerts": {
                    "items": [
                      {
                        "model": "gpt-5.6-terra",
                        "effort": "high",
                        "iq": 72,
                        "average_iq_24h": 80.18,
                        "average_iq_48h": 80.04,
                        "from_24h_average_iq": 8.18,
                        "from_48h_average_iq": 8.04,
                        "from_24h_high_iq": 12.4,
                        "from_48h_high_iq": 12.4
                      },
                      {
                        "model": "gpt-5.6-sol",
                        "effort": "low",
                        "current_iq": 71,
                        "average_iq_24h": 78,
                        "average_iq_48h": 81
                      },
                      {
                        "model": "gpt-5.6-sol",
                        "effort": "medium",
                        "from_24h_average_iq": 8,
                        "from_48h_average_iq": 10
                      }
                    ]
                  }
                }
                """.utf8
            )
        )

        XCTAssertEqual(insights.degradationAlerts.validItems.count, 2)
        let current = try XCTUnwrap(
            insights.degradationAlerts.validItems.first
        )
        XCTAssertEqual(current.from24HourAverageIQ, 8.18)
        XCTAssertEqual(current.from48HourAverageIQ, 8.04)
        XCTAssertEqual(current.from24HourHighIQ, 12.4)
        XCTAssertEqual(current.from48HourHighIQ, 12.4)
        XCTAssertEqual(current.preferred24HourDropIQ, 8.18)
        XCTAssertEqual(current.preferred48HourDropIQ, 8.04)
        XCTAssertEqual(current.largestDrop, 8.18)
        XCTAssertTrue(current.uses24HourAverageComparison)
        XCTAssertTrue(current.uses48HourAverageComparison)
        XCTAssertTrue(current.largestDropUsesAverageComparison)

        let computed = insights.degradationAlerts.validItems[1]
        XCTAssertEqual(computed.preferred24HourDropIQ, 7)
        XCTAssertEqual(computed.preferred48HourDropIQ, 10)
        XCTAssertEqual(computed.largestDrop, 10)
        XCTAssertTrue(computed.uses24HourAverageComparison)
        XCTAssertTrue(computed.uses48HourAverageComparison)
        XCTAssertTrue(computed.largestDropUsesAverageComparison)
    }

    func testDecodesRadarInsightsArrayDegradationAndSecondaryAliases() throws {
        let insights = try JSONDecoder().decode(
            RadarInsightsEnvelope.self,
            from: Data(
                """
                {
                  "schema": "1",
                  "generated_at": "2026-07-26T02:11:28Z",
                  "source_updated_at": "2026-07-26T02:04:17Z",
                  "station_recommendations": [
                    {
                      "key": "background_automation",
                      "rule": "最低费用",
                      "recommendations": [
                        {
                          "model": "gpt-5.6-terra",
                          "effort": "xhigh",
                          "iq": 88.4,
                          "price_usd": 2.5,
                          "minutes": 19
                        }
                      ]
                    }
                  ],
                  "degradation": [
                    {
                      "model": "gpt-5.6-sol",
                      "effort": "ultra",
                      "iq": 92,
                      "degradation_24h_iq": 5.8,
                      "degradation_48h_iq": 9.8,
                      "trend_48h": [1, 2, 3]
                    }
                  ]
                }
                """.utf8
            )
        )

        XCTAssertEqual(insights.sourceUpdatedAt, "2026-07-26T02:04:17Z")
        XCTAssertEqual(
            insights.recommendations.first?.validItems.first?.averageCostUSD,
            2.5
        )
        XCTAssertEqual(
            insights.recommendations.first?.validItems.first?
                .averageDurationMinutes,
            19
        )
        XCTAssertEqual(
            insights.degradationAlerts.validItems.first?.largestDrop,
            9.8
        )
    }

    func testRadarInsightsAllowsEmptyCollectionsAndRejectsOtherSchemas()
        throws
    {
        let empty = try JSONDecoder().decode(
            RadarInsightsEnvelope.self,
            from: Data(
                """
                {
                  "schema": 1,
                  "recommendations": [],
                  "degradation_alerts": []
                }
                """.utf8
            )
        )

        XCTAssertTrue(empty.recommendations.isEmpty)
        XCTAssertTrue(empty.degradationAlerts.validItems.isEmpty)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                RadarInsightsEnvelope.self,
                from: Data(
                    """
                    {
                      "schema": 2,
                      "recommendations": [],
                      "degradation_alerts": []
                    }
                    """.utf8
                )
            )
        )
        for malformedSchema in ["null", #""bad""#, "1.5"] {
            XCTAssertThrowsError(
                try JSONDecoder().decode(
                    RadarInsightsEnvelope.self,
                    from: Data(
                        """
                        {
                          "schema": \(malformedSchema),
                          "data": {
                            "schema": 1,
                            "recommendations": [],
                            "degradation_alerts": []
                          }
                        }
                        """.utf8
                    )
                )
            )
        }
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                RadarInsightsEnvelope.self,
                from: Data(
                    """
                    {
                      "schema": 2,
                      "data": {
                        "schema": 1,
                        "recommendations": [],
                        "degradation_alerts": []
                      }
                    }
                    """.utf8
                )
            )
        )
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                RadarInsightsEnvelope.self,
                from: Data(
                    """
                    {
                      "schema": 1,
                      "data": "malformed"
                    }
                    """.utf8
                )
            )
        )
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                RadarInsightsEnvelope.self,
                from: Data(
                    """
                    {
                      "schema": 1,
                      "recommendations": {},
                      "degradation_alerts": []
                    }
                    """.utf8
                )
            )
        )
    }

    func testFetchRadarInsightsUsesInjectedURLAndFifteenSecondTimeout()
        async throws
    {
        let expectedURL = URL(string: "https://example.test/radar-insights")!
        RadarInsightsURLProtocol.handler = { request in
            XCTAssertEqual(request.url, expectedURL)
            XCTAssertEqual(
                request.timeoutInterval,
                TimeInterval(AppConstants.requestTimeoutSeconds)
            )
            XCTAssertEqual(request.cachePolicy, .useProtocolCachePolicy)
            XCTAssertFalse(request.httpShouldHandleCookies)
            XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
            XCTAssertNil(request.value(forHTTPHeaderField: "Cookie"))
            let response = HTTPURLResponse(
                url: expectedURL,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            return (
                response,
                Data(
                    """
                    {
                      "schema": 1,
                      "recommendations": [],
                      "degradation_alerts": []
                    }
                    """.utf8
                )
            )
        }
        defer {
            RadarInsightsURLProtocol.handler = nil
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [RadarInsightsURLProtocol.self]
        let client = CodexRadarClient(
            radarInsightsURL: expectedURL,
            session: URLSession(configuration: configuration)
        )

        let insights = try await client.fetchRadarInsights()

        XCTAssertEqual(AppConstants.requestTimeoutSeconds, 15)
        XCTAssertEqual(
            AppConstants.radarInsightsRefreshIntervalSeconds,
            600
        )
        XCTAssertEqual(
            AppConstants.radarInsightsURL.absoluteString,
            "https://codexradar.com/api/radar-insights"
        )
        XCTAssertTrue(insights.recommendations.isEmpty)
    }

    func testDecodesCurrentPredictionAndIQPayloads() throws {
        let decoder = JSONDecoder()

        let current = try decoder.decode(RadarCurrent.self, from: Data(currentJSON.utf8))
        XCTAssertFalse(current.windowOpen)
        XCTAssertEqual(current.recommendedAction, "wait")
        XCTAssertEqual(current.lastWindow?.status, "closed")
        XCTAssertNotNil(current.checkedDate)

        let prediction = try decoder.decode(RadarPrediction.self, from: Data(predictionJSON.utf8))
        XCTAssertEqual(prediction.level, "low")
        XCTAssertEqual(prediction.probability24h, 0.11)

        let iq = try decoder.decode(ModelIQEnvelope.self, from: Data(modelIQJSON.utf8))
        XCTAssertEqual(iq.latest?.iqScore, 62.5)
        XCTAssertEqual(iq.latest?.passed, 6)
        XCTAssertEqual(iq.latest?.tasks, 12)
        XCTAssertEqual(iq.latest?.costUSD, 39.94)
        XCTAssertEqual(iq.latest?.cacheHitRateText, "95.0%")
        XCTAssertEqual(iq.latestRows.map(\.label), [
            "GPT-5.5 xhigh",
            "GPT-5.5 high",
            "GPT-5.4 high"
        ])
        XCTAssertEqual(iq.latestRows.compactMap { $0.snapshot.iqScore }, [62.5, 75.0, 87.5])
        XCTAssertEqual(iq.quotaRadar?.rows.count, 3)
        XCTAssertEqual(iq.quotaRadar?.rows.first?.tier, "20x Pro")
        XCTAssertEqual(iq.quotaRadar?.rows.first?.fiveHourUSD, 276.44)
        XCTAssertEqual(iq.quotaRadar?.rows.first?.sevenDayUSD, 1658.63)
        XCTAssertEqual(iq.quotaRadar?.sevenDayTrendDelta20x ?? 0, 24.35, accuracy: 0.001)

        let ratings = try decoder.decode(ModelRatingsEnvelope.self, from: Data(modelRatingsJSON.utf8))
        let rating = ratings.rating(for: iq.latest)
        XCTAssertEqual(rating?.average, 9.4)
        XCTAssertEqual(rating?.count, 10)
        XCTAssertNil(ratings.rating(for: iq.latestRows[1].snapshot))
        XCTAssertEqual(ratings.rating(for: iq.latestRows.last?.snapshot)?.average, 8.1)
    }

    func testMatchingModelRatingMayHaveNoScoresYet() throws {
        let iq = try JSONDecoder().decode(
            ModelIQEnvelope.self,
            from: Data(modelIQJSON.utf8)
        )
        let ratings = try JSONDecoder().decode(
            ModelRatingsEnvelope.self,
            from: Data(
                """
                {
                  "models": [
                    {
                      "id": "gpt-5.5-xhigh",
                      "label": "GPT-5.5 xhigh",
                      "group": "GPT-5.5",
                      "average": null,
                      "count": 0
                    }
                  ]
                }
                """.utf8
            )
        )

        let rating = try XCTUnwrap(ratings.rating(for: iq.latest))
        XCTAssertNil(rating.average)
        XCTAssertEqual(rating.count, 0)
    }

    func testDecodesQuotaRadarPlanMatrix() throws {
        let iq = try JSONDecoder().decode(
            ModelIQEnvelope.self,
            from: Data(
                """
                {
                  "quota_radar": {
                    "schema": 3,
                    "type": "quota_reference_snapshot",
                    "recorded_at": "2026-10-17T13:01:28.809672+08:00",
                    "token_unit": "100M_tokens_per_week",
                    "currency": "USD",
                    "approximate": true,
                    "reference_note": {
                      "zh": "公开参考快照",
                      "en": "Public reference snapshot"
                    },
                    "reference_url": "https://modeldial.com",
                    "plans": [
                      {
                        "id": "pro100",
                        "label": {"zh": "Pro 100", "en": "Pro 100"},
                        "monthly_usd": 100,
                        "rows": [
                          {
                            "model": "gpt-5.6-sol-ultra",
                            "label": "GPT-5.6 Sol ultra",
                            "weekly_tokens_100m": 1.25,
                            "weekly_api_equivalent_usd": 250,
                            "status": "reference"
                          },
                          {
                            "model": "gpt-5.5-codex",
                            "label": "GPT-5.5 Codex",
                            "weekly_tokens_100m": null,
                            "weekly_api_equivalent_usd": null,
                            "status": "no_sample"
                          }
                        ]
                      }
                    ]
                  }
                }
                """.utf8
            )
        )

        let quota = try XCTUnwrap(iq.quotaRadar)
        XCTAssertTrue(quota.hasData)
        XCTAssertEqual(quota.schema, 3)
        XCTAssertEqual(quota.type, "quota_reference_snapshot")
        XCTAssertEqual(quota.tokenUnit, "100M_tokens_per_week")
        XCTAssertEqual(quota.currency, "USD")
        XCTAssertEqual(quota.approximate, true)
        XCTAssertEqual(quota.referenceNote?.zh, "公开参考快照")
        XCTAssertEqual(quota.referenceURL, "https://modeldial.com")
        XCTAssertTrue(quota.rows.isEmpty)
        XCTAssertEqual(quota.plans.count, 1)
        XCTAssertEqual(quota.plans[0].id, "pro100")
        XCTAssertEqual(quota.plans[0].monthlyUSD, 100)
        XCTAssertEqual(quota.plans[0].rows.count, 2)
        XCTAssertEqual(quota.plans[0].rows[0].weeklyTokens100M, 1.25)
        XCTAssertEqual(quota.plans[0].rows[0].weeklyAPIEquivalentUSD, 250)
        XCTAssertNil(quota.plans[0].rows[1].weeklyTokens100M)
        XCTAssertEqual(quota.plans[0].rows[1].status, "no_sample")
    }

    func testDecodesEmbeddedCurrentPayload() throws {
        let current = try JSONDecoder().decode(RadarCurrent.self, from: Data(currentV2JSON.utf8))

        XCTAssertEqual(current.schemaVersion, "2.0")
        XCTAssertEqual(current.checkedAt, "2026-06-08T10:52:35.324184+08:00")
        XCTAssertFalse(current.windowOpen)
        XCTAssertEqual(current.recommendedAction, "wait")
        XCTAssertEqual(current.lastWindow?.id, "codex-speed-window-2026-06-04-codex")
        XCTAssertEqual(current.lastWindow?.status, "closed")
        XCTAssertEqual(current.prediction?.level, "low")
        XCTAssertEqual(current.predictionDetail?.reasoningSummary, "官方关注点集中在个人 10X 用量奖励。")
        XCTAssertEqual(current.predictionDetail?.probability24h, 0.17)
        XCTAssertEqual(current.modelIQ?.latest?.iqScore, 62.5)
        XCTAssertEqual(current.modelIQ?.latest?.passed, 5)
        XCTAssertEqual(current.modelIQ?.latest?.tasks, 12)
    }

    func testDecodesDistributedModelIQAveragesAndSource() throws {
        let iq = try JSONDecoder().decode(
            ModelIQEnvelope.self,
            from: Data(distributedModelIQJSON.utf8)
        )

        XCTAssertEqual(iq.latest?.iqScore, 105.1)
        XCTAssertEqual(iq.latest?.passed, 76)
        XCTAssertEqual(iq.latest?.tasks, 109)
        XCTAssertEqual(iq.latest?.costUSD, 1_047.309802)
        XCTAssertEqual(iq.latest?.averageCostUSD, 9.608347)
        XCTAssertEqual(iq.latest?.displayedCostUSD, 9.608347)
        XCTAssertEqual(iq.latest?.averageTaskSeconds, 2_217.055)
        XCTAssertEqual(iq.latest?.averageTaskTimeHuman, "37分钟")
        XCTAssertTrue(iq.latest?.usesPerTaskAverages == true)
        XCTAssertTrue(iq.dataSource?.isDistributedCommunityRuns == true)
        XCTAssertEqual(iq.dataSource?.validCells, 984)
        XCTAssertEqual(iq.dataSource?.linkURL?.host, "deng.codexradar.com")
        XCTAssertEqual(iq.latestRows.map(\.label), [
            "GPT-5.6 Sol max",
            "GPT-5.6 Sol high",
            "GPT-5.6 Terra max",
            "GPT-5.6 Luna high",
            "GPT-5.5 high"
        ])

        let legacyRatings = try JSONDecoder().decode(
            ModelRatingsEnvelope.self,
            from: Data(modelRatingsJSON.utf8)
        )
        XCTAssertNil(legacyRatings.rating(for: iq.latest))
    }

    func testBuildsFallbackCurrentFromHomepageHTML() throws {
        let current = try CodexRadarClient.currentFromHomepageHTML(homepageHTML, checkedAt: Date(timeIntervalSince1970: 1_781_510_400))

        XCTAssertEqual(current.schemaVersion, "homepage-fallback-v1")
        XCTAssertFalse(current.windowOpen)
        XCTAssertEqual(current.recommendedAction, "wait")
        XCTAssertEqual(current.lastWindow?.status, "retired")
        XCTAssertEqual(current.predictionDetail?.probability24h, 0)
        XCTAssertEqual(current.modelIQ?.latest?.date, "2026-06-14")
        XCTAssertEqual(current.modelIQ?.latest?.model, "GPT-5.5")
        XCTAssertEqual(current.modelIQ?.latest?.iqScore, 62.5)
        XCTAssertEqual(current.modelIQ?.latest?.passed, 5)
        XCTAssertEqual(current.modelIQ?.latest?.tasks, 12)
        XCTAssertEqual(current.modelIQ?.latest?.costUSD, 37.59)
        XCTAssertEqual(current.modelIQ?.latest?.wallTimeText, "183分钟")
        XCTAssertEqual(current.modelIQ?.latest?.cacheHitRateText, "94.3%")
        XCTAssertEqual(current.siteAnnouncement?.label, "公告 📣")
        XCTAssertTrue(current.siteAnnouncement?.message?.contains("Polymarket GPT-5.6") == true)
        XCTAssertEqual(current.siteAnnouncement?.updatedLabel, "数据更新时间 2026-07-07 08:49:36 北京时间")
        XCTAssertEqual(current.siteAnnouncement?.sourceURL, "https://polymarket.com/event/gpt-5pt6-released-onptptpt-20260623051439980")
        XCTAssertEqual(
            current.siteAnnouncement?.sourceLinkURL?.host,
            "polymarket.com"
        )
        XCTAssertEqual(current.resetJudgement?.updatedLabel, "7月3日08:08研判")
        XCTAssertEqual(current.resetJudgement?.title, "发卡路径占优")
        XCTAssertEqual(current.resetJudgement?.cards.count, 2)
        XCTAssertEqual(current.resetJudgement?.cards.first?.label, "发重置卡")
        XCTAssertEqual(current.resetJudgement?.cards.first?.level, "高 · 基本已触发")
        XCTAssertEqual(current.resetJudgement?.reasons.count, 2)
        XCTAssertEqual(current.communityKnowledge?.title, "重置卡过期时间自查")
        XCTAssertEqual(current.communityKnowledges.count, 1)
        XCTAssertTrue(current.communityKnowledge?.prompt?.contains("rate-limit reset credits") == true)
        XCTAssertTrue(current.communityKnowledge?.prompt?.contains("不要打印 access_token") == true)
    }

    func testBuildsSiteAnnouncementFromCurrentResetMarkup() throws {
        let html = """
        <html>
          <head>
            <title>9月8日 GPT-5.6 Sol max: IQ指数 106.7, 80/112, 费用 $7.2, 耗时 33分钟, cache命中率 97.6%</title>
          </head>
          <body>
            <section class="site-announcement site-announcement-reset" data-speed-window="open" aria-label="官方重置公告">
              <span class="site-announcement-label">官方公告</span>
              <div class="site-announcement-main site-announcement-reset-main">
                <div class="site-announcement-heading">
                  <strong class="site-announcement-headline">全体付费订阅用量重置</strong>
                  <span class="site-announcement-lead">预计北京时间 9 月 8 日 10:00 左右</span>
                </div>
                <p class="site-announcement-reset-detail">Tibo 原文写作“around 6pm PST today”；实际完成仍待确认。</p>
                <a href="https://x.com/thsottiaux/status/2097043464538264003" class="site-announcement-source site-announcement-reset-source" target="_blank" rel="noreferrer">查看 Tibo 官方原帖 ↗</a>
              </div>
            </section>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_789_000_000)
        )

        XCTAssertEqual(current.siteAnnouncement?.label, "官方公告")
        XCTAssertEqual(
            current.siteAnnouncement?.updatedLabel,
            "预计北京时间 9 月 8 日 10:00 左右"
        )
        XCTAssertEqual(
            current.siteAnnouncement?.message,
            "全体付费订阅用量重置 — Tibo 原文写作“around 6pm PST today”；实际完成仍待确认。"
        )
        XCTAssertEqual(
            current.siteAnnouncement?.sourceLabel,
            "查看 Tibo 官方原帖 ↗"
        )
        XCTAssertEqual(
            current.siteAnnouncement?.sourceLinkURL?.absoluteString,
            "https://x.com/thsottiaux/status/2097043464538264003"
        )
    }

    func testBuildsSiteAnnouncementFromCurrentNewsMarkup() throws {
        let html = """
        <html>
          <head>
            <title>9月11日 GPT-5.6 Sol max: IQ指数 110.3, 82/112, 费用 $7.34, 耗时 34分钟, cache命中率 97.2%</title>
          </head>
          <body>
            <section class="site-announcement site-announcement-news" aria-label="重要公告">
              <div id="pro-subscription-announcement" class="site-announcement-main pro-subscription-announcement">
                <div class="site-announcement-heading">
                  <strong class="site-announcement-headline">OpenAI 官方已停止新 Pro 订阅</strong>
                </div>
                <p class="site-announcement-lead pro-subscription-announcement-copy">现有订阅用户需要保持自动续费。</p>
                <p class="site-announcement-lead pro-subscription-announcement-maintenance-copy">部分公开数据可能暂时延迟更新。</p>
                <a class="pro-subscription-announcement-link" href="assets/announcement.jpg?v=1" target="_blank" rel="noreferrer">
                  <img class="site-announcement-image" src="assets/announcement.jpg?v=1" alt="公告截图">
                </a>
              </div>
            </section>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_789_000_000)
        )

        XCTAssertNil(current.siteAnnouncement?.updatedLabel)
        XCTAssertEqual(
            current.siteAnnouncement?.message,
            "OpenAI 官方已停止新 Pro 订阅\n\n现有订阅用户需要保持自动续费。\n\n部分公开数据可能暂时延迟更新。"
        )
        XCTAssertNil(current.siteAnnouncement?.sourceLabel)
        XCTAssertEqual(
            current.siteAnnouncement?.sourceLinkURL?.absoluteString,
            "https://codexradar.com/assets/announcement.jpg?v=1"
        )
    }

    func testSiteAnnouncementRejectsNonHTTPSourceURL() throws {
        let announcement = try JSONDecoder().decode(
            SiteAnnouncement.self,
            from: Data(
                #"{"label":"Notice","message":"Read this","source_url":"file:///tmp/private"}"#.utf8
            )
        )

        XCTAssertNil(announcement.sourceLinkURL)
    }

    func testBuildsResetJudgementFromCurrentHomepageCardMarkup() throws {
        let current = try CodexRadarClient.currentFromHomepageHTML(
            currentResetJudgementHTML,
            checkedAt: Date(timeIntervalSince1970: 1_785_438_400)
        )

        XCTAssertEqual(current.resetJudgement?.updatedLabel, "事件更新 7月29日 13:42")
        XCTAssertEqual(current.resetJudgement?.title, "官方源快车")
        XCTAssertEqual(current.resetJudgement?.cards.count, 2)
        XCTAssertEqual(current.resetJudgement?.cards.first?.label, "发重置卡")
        XCTAssertEqual(current.resetJudgement?.cards.first?.level, "未宣布")
        XCTAssertEqual(
            current.resetJudgement?.cards.first?.summary,
            "本轮是直接重置 — 本轮官方信号指向直接用量重置，不代表新增可储存的 banked reset。"
        )
        XCTAssertEqual(current.resetJudgement?.cards.last?.label, "硬重置")
        XCTAssertEqual(current.resetJudgement?.cards.last?.level, "已落地")
        XCTAssertEqual(
            current.resetJudgement?.cards.last?.summary,
            "官方重置完成 — 7月29日 12:09，Tibo 确认直接用量重置已完成；当前没有开启的速蹬窗口。"
        )
        XCTAssertTrue(current.resetJudgement?.reasons.isEmpty == true)
    }

    func testBuildsDistributedModelIQFromHomepageHTML() throws {
        let html = """
        <html><body>
          <div class="model-iq-chart-view" data-model-iq-chart-view="iq">
            <svg>
              <circle data-model-key="gpt_56_sol_max" data-model-iq-tooltip-key="iq|2026-07-17T13:03:49+08:00|103.200000" aria-label="17日13时 Sol max: IQ指数 103.2, 74/108, 平均费用 $9.92, 平均耗时 38分钟, cache命中率 97.8%"></circle>
              <circle data-model-key="gpt_56_sol_max" data-model-iq-tooltip-key="iq|2026-07-17T14:35:21+08:00|105.100000" aria-label="17日14时 Sol max: IQ指数 105.1, 76/109, 平均费用 $9.61, 平均耗时 37分钟, cache命中率 97.9%"></circle>
              <circle data-model-key="gpt_56_terra_high" data-model-iq-tooltip-key="iq|2026-07-17T14:35:21+08:00|77.900000" aria-label="17日14时 Terra high: IQ指数 77.9, 46/89, 平均费用 $1.32, 平均耗时 14分钟, cache命中率 96.2%"></circle>
            </svg>
          </div>
          <div class="model-iq-chart-view" data-model-iq-chart-view="value" hidden>
            <circle data-model-key="gpt_56_sol_max" data-model-iq-tooltip-key="value|2026-07-17T14:35:21+08:00|104.619184" aria-label="17日14时 Sol max: IQ指数 105.1, 76/109, 平均费用 $9.61, 平均耗时 37分钟, cache命中率 97.9%"></circle>
          </div>
        </body></html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_784_256_000)
        )

        XCTAssertEqual(current.modelIQ?.latest?.date, "2026-07-17T14:35:21+08:00")
        XCTAssertEqual(current.modelIQ?.latest?.model, "gpt-5.6-sol")
        XCTAssertEqual(current.modelIQ?.latest?.reasoningEffort, "max")
        XCTAssertEqual(current.modelIQ?.latest?.iqScore, 105.1)
        XCTAssertEqual(current.modelIQ?.latest?.passed, 76)
        XCTAssertEqual(current.modelIQ?.latest?.tasks, 109)
        XCTAssertNil(current.modelIQ?.latest?.costUSD)
        XCTAssertEqual(current.modelIQ?.latest?.averageCostUSD, 9.61)
        XCTAssertEqual(current.modelIQ?.latest?.averageTaskSeconds, 2_220)
        XCTAssertEqual(current.modelIQ?.latest?.cacheHitRateText, "97.9%")
        XCTAssertEqual(current.modelIQ?.comparisons.count, 1)
        XCTAssertTrue(current.modelIQ?.dataSource?.isDistributedCommunityRuns == true)
    }

    func testMergesIntelligenceEfficiencyPointsIntoDistributedModelIQ() throws {
        let decoder = JSONDecoder()
        let current = try decoder.decode(ModelIQEnvelope.self, from: Data(distributedModelIQJSON.utf8))
        let efficiency = try decoder.decode(
            IntelligenceEfficiencyEnvelope.self,
            from: Data(intelligenceEfficiencyJSON.utf8)
        )

        let merged = current.merging(intelligenceEfficiency: efficiency)

        XCTAssertEqual(merged.updatedAt, "2026-07-22T10:02:00+08:00")
        XCTAssertEqual(merged.latest?.iqScore, 104.5)
        XCTAssertEqual(merged.latest?.passed, 78)
        XCTAssertEqual(merged.latest?.tasks, 112)
        XCTAssertEqual(merged.latest?.averageCostUSD, 9.2)
        XCTAssertEqual(merged.latest?.averageTaskSeconds, 2_160)
        XCTAssertEqual(merged.latest?.costUSD, 1_047.309802)
        XCTAssertEqual(
            merged.dataSource?.validCells,
            merged.latestRows.compactMap {
                $0.snapshot.validTasks ?? $0.snapshot.tasks
            }.reduce(0, +)
        )
        XCTAssertEqual(merged.dataSource?.validCells, 717)
        XCTAssertEqual(merged.latestRows.count, 7)
        XCTAssertTrue(merged.latestRows.contains { $0.label == "GPT-5.6 Sol ultra" })
        XCTAssertTrue(merged.latestRows.contains { $0.label == "GPT-5.6 Luna low" })
    }

    func testHomepageFallbackUsesDynamicIntelligenceEfficiencyData() throws {
        let efficiency = try JSONDecoder().decode(
            IntelligenceEfficiencyEnvelope.self,
            from: Data(intelligenceEfficiencyJSON.utf8)
        )

        let current = try CodexRadarClient.currentFromHomepageHTML(
            "<html><body><h1>Codex Radar</h1></body></html>",
            checkedAt: Date(timeIntervalSince1970: 1_784_256_000),
            intelligenceEfficiency: efficiency
        )

        XCTAssertEqual(current.schemaVersion, "homepage-fallback-v1")
        XCTAssertEqual(current.modelIQ?.latest?.model, "gpt-5.6-sol")
        XCTAssertEqual(current.modelIQ?.latest?.reasoningEffort, "max")
        XCTAssertEqual(current.modelIQ?.latestRows.count, 3)
        XCTAssertEqual(current.modelIQ?.dataSource?.validCells, 336)
        XCTAssertTrue(current.modelIQ?.dataSource?.isDistributedCommunityRuns == true)
        XCTAssertEqual(current.modelIQ?.dataSource?.linkURL?.host, "deng.codexradar.com")
    }

    func testBuildsCommunityKnowledgeFromGuideDiv() throws {
        let html = """
        <html>
          <head>
            <title>7月12日 Sol max: IQ指数 105.0, 7/10, 费用 $58.4, 耗时 30分钟, cache命中率 97.6%</title>
          </head>
          <body>
            <section class="community-knowledge" aria-label="Codex 社区知识分享">
              <div class="community-knowledge-grid">
                <article class="community-knowledge-card">
                  <div class="community-knowledge-card-main">
                    <h2>如何开启 Max 推理强度</h2>
                  </div>
                  <div class="community-knowledge-guide" data-site-announcement-prompt hidden>
                    <p>打开 Codex 设置 → Configuration → Model features → Available reasoning efforts，勾选 Max。</p>
                    <img src="assets/codex-enable-max-reasoning-20260711.png" alt="在 Codex Configuration 的 Available reasoning efforts 中开启 Max">
                  </div>
                </article>
                <article class="community-knowledge-card">
                  <div class="community-knowledge-card-main">
                    <h2>推理强度中英文对照</h2>
                  </div>
                  <div class="community-knowledge-guide" data-site-announcement-prompt hidden>
                    <img src="assets/codex-reasoning-effort.png" alt="轻度 low、中 medium、高 high、极高 xhigh、最高 max、极高 ultra">
                  </div>
                </article>
                <article class="community-knowledge-card">
                  <div class="community-knowledge-card-main">
                    <h2>DeepSeek 官方 Codex 接入指南</h2>
                    <p>按照 DeepSeek 官方配置步骤，在 Codex 中接入并使用 DeepSeek 模型。</p>
                  </div>
                  <div class="community-knowledge-actions">
                    <a href="https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/codex/">查看指南</a>
                  </div>
                </article>
              </div>
            </section>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_783_824_000)
        )

        XCTAssertEqual(current.communityKnowledge?.title, "如何开启 Max 推理强度")
        XCTAssertEqual(current.communityKnowledges.count, 3)
        XCTAssertTrue(current.communityKnowledge?.prompt?.contains("Available reasoning efforts") == true)
        XCTAssertEqual(
            current.communityKnowledges[1].prompt,
            "轻度 low、中 medium、高 high、极高 xhigh、最高 max、极高 ultra"
        )
        XCTAssertEqual(
            current.communityKnowledges[2].prompt,
            "按照 DeepSeek 官方配置步骤，在 Codex 中接入并使用 DeepSeek 模型。"
        )
        XCTAssertEqual(
            current.communityKnowledges[2].sourceLinkURL?.absoluteString,
            "https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/codex/"
        )
        XCTAssertEqual(current.communityKnowledges[2].sourceLabel, "查看指南")
    }

    func testCommunityDirectoryAddsCardsWithoutReplacingOtherSignals() throws {
        let original = try JSONDecoder().decode(RadarCurrent.self, from: Data(#"{"checked_at":"2026-01-01T00:00:00Z","status":"normal"}"#.utf8))
        let html = """
        <section class="community-knowledge" id="community-notes">
          <article class="community-knowledge-card">
            <div class="community-knowledge-card-main"><h2>Example guide</h2><p>Read the settings.</p></div>
          </article>
        </section>
        """
        let enriched = try CodexRadarClient.currentByMergingCommunityKnowledge(original, html: html)
        XCTAssertEqual(enriched.communityKnowledges.count, 1)
        XCTAssertEqual(enriched.communityKnowledge?.title, "Example guide")
        XCTAssertEqual(enriched.communityKnowledge?.prompt, "Read the settings.")
        XCTAssertEqual(enriched.checkedAt, original.checkedAt)
        XCTAssertEqual(enriched.status, original.status)
        XCTAssertEqual(try CodexRadarClient.currentByMergingCommunityKnowledge(enriched, html: "<html></html>"), enriched)
    }

    func testCommunityKnowledgeRejectsNonHTTPSourceURL() throws {
        let knowledge = try JSONDecoder().decode(
            CommunityKnowledge.self,
            from: Data(
                #"{"title":"Local file","prompt":"Do not open it","source_url":"file:///tmp/private"}"#.utf8
            )
        )

        XCTAssertNil(knowledge.sourceLinkURL)
    }

    func testBuildsFastRadarFromHomepageHTML() throws {
        let html = """
        <html>
          <head>
            <title>7月13日 Sol max: IQ指数 150.0, 10/10, 费用 $34.9, 耗时 27分钟, cache命中率 95.6%</title>
          </head>
          <body>
            <section class="fast-radar" id="fast-radar" aria-label="Fast 雷达">
              <div class="fast-radar-head">
                <div>
                  <h2>Fast 雷达 <em>7月12日16:32更新</em></h2>
                </div>
                <span>从标准改成 Fast，以 2.5 倍的成本到底快了多少？</span>
              </div>
              <div class="fast-radar-summary" aria-label="Fast 模式速览">
                <div><span>体感加速</span><strong>⚡️1.381 倍</strong></div>
                <div><span>首字延迟减少</span><strong>0.08 秒</strong></div>
                <div><span>Token 生成速度加速</span><strong>⚡️1.504 倍</strong></div>
              </div>
              <div class="fast-radar-table" role="table" aria-label="Fast 雷达">
                <div class="fast-radar-row fast-radar-row-head" role="row">
                  <span>模型</span>
                  <span>体感加速 · E2E</span>
                  <span>首字延迟减少 · TTFT</span>
                  <span>Token 生成速度加速 · TPS</span>
                </div>
                <div class="fast-radar-row" role="row">
                  <div class="fast-radar-model"><strong>Sol</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-e2e" data-label="体感加速"><span>47.26s → 33.79s</span><strong>⚡️1.399×</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-ttft" data-label="首字延迟减少"><span>9.98s → 9.08s</span><strong>快 9.0%</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-tps" data-label="Token 生成速度加速"><span>55.75 → 84.23</span><strong>⚡️1.511×</strong></div>
                </div>
                <div class="fast-radar-row" role="row">
                  <div class="fast-radar-model"><strong>Terra</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-e2e" data-label="体感加速"><span>44.61s → 34.10s</span><strong>⚡️1.308×</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-ttft is-regression" data-label="首字延迟减少"><span>7.17s → 9.10s</span><strong>慢 26.9%</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-tps" data-label="Token 生成速度加速"><span>55.53 → 83.37</span><strong>⚡️1.501×</strong></div>
                </div>
              </div>
              <div class="fast-radar-explain">
                <p>测试方法：Standard 与 Fast 各独立运行 3 次并取算术平均。</p>
              </div>
            </section>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_783_910_400)
        )

        XCTAssertEqual(current.fastRadar?.title, "Fast 雷达")
        XCTAssertEqual(current.fastRadar?.updatedLabel, "7月12日16:32更新")
        XCTAssertEqual(current.fastRadar?.summary.count, 3)
        XCTAssertEqual(current.fastRadar?.rows.count, 2)
        XCTAssertEqual(current.fastRadar?.rows.first?.model, "Sol")
        XCTAssertEqual(current.fastRadar?.rows.first?.e2e?.value, "⚡️1.399×")
        XCTAssertEqual(current.fastRadar?.rows.last?.ttft?.value, "慢 26.9%")
        XCTAssertTrue(current.fastRadar?.method?.contains("Standard 与 Fast") == true)
    }

    func testBuildsLiveSpeedRadarFromHomepageHTML() throws {
        let html = """
        <html>
          <head>
            <title>10月26日 GPT-6.1 Sol: IQ指数 120.0, 20/20, 费用 $2.0, 耗时 20分钟, cache命中率 90%</title>
          </head>
          <body>
            <div class="speed-overview" id="speed-radar">
              <h2>全站实时均速</h2>
              <table>
                <thead><tr>
                  <th>模型</th><th>Harness · 请求</th><th>实时均速</th>
                  <th>趋势</th><th>请求合计</th><th>设备</th>
                </tr></thead>
                <tbody>
                  <tr>
                    <th scope="row"><strong>GPT-6.1 Sol</strong></th><td>Codex 876</td>
                    <td><span>25.0 tok/s</span></td><td>—</td><td>876</td><td>43</td>
                  </tr>
                  <tr>
                    <th scope="row">GPT-6 Astra</th><td>Codex 193</td>
                    <td>21.5 tok/s</td><td>—</td><td>193</td><td>17</td>
                  </tr>
                </tbody>
              </table>
              <p>速度雷达 · 社区实测 · 最近5分钟 · 包含首字等待，客户端、上下文与档位混合。</p>
            </div>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_793_000_000)
        )

        XCTAssertEqual(current.fastRadar?.title, "全站实时均速")
        XCTAssertEqual(current.fastRadar?.summary.count, 2)
        XCTAssertEqual(current.fastRadar?.summary.first?.label, "GPT-6.1 Sol · TPS")
        XCTAssertEqual(current.fastRadar?.rows.count, 2)
        XCTAssertEqual(current.fastRadar?.rows.first?.model, "GPT-6.1 Sol")
        XCTAssertEqual(current.fastRadar?.rows.first?.e2e?.value, "Codex 876")
        XCTAssertEqual(current.fastRadar?.rows.first?.ttft?.value, "876")
        XCTAssertEqual(current.fastRadar?.rows.first?.tps?.value, "25.0 tok/s")
        XCTAssertTrue(current.fastRadar?.method?.contains("最近5分钟") == true)
    }

    func testBuildsFastRadarFromCurrentSummaryAndMethodMarkup() throws {
        let html = """
        <html>
          <head>
            <title>9月9日 Astra medium: IQ指数 109.0, 81/112, 费用 $7.3, 耗时 34分钟, cache命中率 97.2%</title>
          </head>
          <body>
            <section id="fast-radar" class="fast-radar" aria-label="Fast 雷达">
              <div class="fast-radar-head">
                <div>
                  <h2>Fast 雷达 <em>更新 9月8日 23:43</em></h2>
                </div>
                <span>Astra medium · Standard → Fast</span>
              </div>
              <div class="fast-radar-summary" aria-label="Fast 模式速览">
                <div class=""><span>体感加速</span><strong>1.687×</strong></div>
                <div class="is-regression"><span>首可见输出延迟减少</span><strong>慢 4.2%</strong></div>
                <div data-kind="tps"><span>Token 生成速度加速</span><strong>不可测</strong></div>
              </div>
              <div class="fast-radar-table" role="table" aria-label="Fast 雷达">
                <div class="fast-radar-row" role="row">
                  <div class="fast-radar-model"><strong>Astra medium</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-e2e" data-label="体感加速"><span>70.81s → 41.96s</span><strong>1.687×</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-ttft" data-label="首可见输出延迟减少"><span>70.56s → 41.72s</span><strong>快 40.9%</strong></div>
                  <div class="fast-radar-metric fast-radar-metric-tps" data-label="Token 生成速度加速"><span>无可测流式区间</span><strong>不可测</strong></div>
                </div>
              </div>
              <section class="fast-radar-history"><p>历史数据</p></section>
              <details class="fast-radar-explain">
                <summary>测试方法</summary>
                <p>测试方法：Standard 与 Fast 各独立运行 3 次。</p>
              </details>
            </section>
          </body>
        </html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(
            html,
            checkedAt: Date(timeIntervalSince1970: 1_789_000_000)
        )

        XCTAssertEqual(current.fastRadar?.title, "Fast 雷达")
        XCTAssertEqual(current.fastRadar?.summary.count, 3)
        XCTAssertEqual(current.fastRadar?.summary.first?.label, "体感加速")
        XCTAssertEqual(current.fastRadar?.summary.first?.value, "1.687×")
        XCTAssertEqual(current.fastRadar?.summary.last?.value, "不可测")
        XCTAssertEqual(current.fastRadar?.rows.first?.model, "Astra medium")
        XCTAssertTrue(current.fastRadar?.method?.contains("各独立运行 3 次") == true)
    }

    func testBuildsFastRadarSummaryFromPerEffortSpeedTable() throws {
        let html = """
        <html><head>
          <title>9月9日 Astra medium: IQ指数 109.0, 81/112, 费用 $7.3, 耗时 34分钟, cache命中率 97.2%</title>
        </head><body>
          <section class="fast-radar" id="fast-radar">
            <div class="fast-radar-head"><div>
              <h2>Fast 加速雷达 <em>9月14日09:25更新</em></h2>
            </div><span>GPT-6 Astra</span></div>
            <div class="fast-simple" role="table">
              <div class="fast-simple-row fast-simple-header" role="row">
                <span>模型档位</span><span>Standard</span><span>Fast</span><span>速度倍数</span>
              </div>
              <div class="fast-simple-row" role="row" data-fast-simple-effort="low">
                <strong role="cell">Astra low<small data-fast-simple-time>9月14日 09:21</small></strong>
                <span role="cell" class="fast-simple-standard">33.3</span>
                <span role="cell" class="fast-simple-speed">62.1</span>
                <strong role="cell" class="fast-simple-ratio" data-ratio-state="valid">⚡1.87×</strong>
              </div>
              <div role="row" class="fast-simple-row is-regression">
                <strong role="cell">Astra medium<small data-fast-simple-time>
                  9月14日 09:25
                </small></strong>
                <span>33.3</span><span>30.0</span>
                <strong class="fast-simple-ratio is-regression">0.90×</strong>
              </div>
              <div class="fast-simple-row">
                <strong>Astra high</strong><span>—</span><span>—</span>
                <strong class="fast-simple-ratio" data-ratio-state="unavailable">不可测</strong>
              </div>
              <div class="fast-simple-row">
                <strong><small>更新时间</small></strong><span>—</span><span>—</span>
                <strong class="fast-simple-ratio">2.0×</strong>
              </div>
            </div>
            <details class="fast-radar-explain"><summary>历史与测试详情</summary>
              <p>每档测试：Standard 3 次 + Fast 3 次，同一道计数题。</p>
            </details>
          </section>
          <div class="fast-simple-row">
            <strong>Unrelated model</strong><span>1</span><span>9</span>
            <strong class="fast-simple-ratio">9×</strong>
          </div>
        </body></html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(html)
        let summary = try XCTUnwrap(current.fastRadar?.summary)

        XCTAssertEqual(summary.map(\.label), ["Astra low · TPS", "Astra medium · TPS", "Astra high · TPS"])
        XCTAssertEqual(summary.map(\.value), ["⚡1.87×", "0.90×", "不可测"])
        XCTAssertEqual(current.fastRadar?.title, "Fast 加速雷达")
        XCTAssertEqual(current.fastRadar?.subtitle, "GPT-6 Astra")
        XCTAssertEqual(current.fastRadar?.method, "每档测试：Standard 3 次 + Fast 3 次，同一道计数题。")
        let currentMarkup = html.replacingOccurrences(
            of: #"(?s)<details class="fast-radar-explain">.*?</details>"#,
            with: #"<p class="fast-radar-method"><strong>测试方法：</strong> 使用同一道计数题，配对比较 Standard 与 Fast。</p>"#,
            options: .regularExpression
        )
        let updated = try CodexRadarClient.currentFromHomepageHTML(currentMarkup)
        XCTAssertEqual(updated.fastRadar?.method, "测试方法： 使用同一道计数题，配对比较 Standard 与 Fast。")
        XCTAssertEqual(updated.fastRadar?.summary, current.fastRadar?.summary)

    }

    func testBuildsFastRadarFromCurrentCardMarkupWithNestedHistory() throws {
        let html = """
        <html><head>
          <title>9月25日 Astra medium: IQ指数 109.0, 81/112, 费用 $7.3, 耗时 34分钟, cache命中率 97.2%</title>
        </head><body>
          <section class="fast-radar" id="fast-radar" aria-label="Fast 加速雷达">
            <div class="fast-radar-head">
              <h2>Fast 加速雷达</h2>
              <div class="fast-radar-meta"><span>9月24日 22:11</span><span>GPT-6 · medium</span></div>
            </div>
            <p class="fast-radar-intro">普通 Standard → 加速 Fast。</p>
            <div class="fast-radar-cards">
              <article class="fast-radar-card" data-fast-current-model="astra">
                <h3>GPT-6 Astra medium<small>3 组配对 · 6 次样本</small></h3>
                <dl>
                  <div class="fast-radar-metric" data-fast-metric="e2e_seconds">
                    <dt>总耗时 <small>(秒)</small></dt>
                    <dd class="fast-radar-pair"><span>69.14</span> → <span>40.69</span></dd>
                    <dd class="fast-radar-change">缩短 41.1%</dd>
                  </div>
                  <div data-fast-metric="ttft_seconds" class="fast-radar-metric">
                    <dt>首字等待 <small>(秒)</small></dt>
                    <dd class="fast-radar-pair"><span>8.36</span> → <span>5.71</span></dd>
                    <dd class="fast-radar-change">缩短 31.7%</dd>
                  </div>
                  <div class="fast-radar-metric" data-fast-metric="tps">
                    <dt>输出速度 <small>(tokens/s)</small></dt>
                    <dd class="fast-radar-pair"><span>46.2</span> → <span>73.4</span></dd>
                    <dd class="fast-radar-change">提升 58.9%</dd>
                  </div>
                </dl>
              </article>
            </div>
            <details class="fast-radar-explain"><summary>历史与测试详情</summary>
              <section class="fast-radar-history"><p>这不是测试方法。</p></section>
              <details class="fast-radar-explain"><summary>测试方法</summary>
                <p>三个模型均为 medium；每模型使用三组独立 Standard/Fast 配对。</p>
              </details>
            </details>
          </section>
        </body></html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(html)
        let fastRadar = try XCTUnwrap(current.fastRadar)

        XCTAssertEqual(fastRadar.title, "Fast 加速雷达")
        XCTAssertEqual(fastRadar.updatedLabel, "9月24日 22:11")
        XCTAssertEqual(fastRadar.subtitle, "GPT-6 · medium")
        XCTAssertEqual(fastRadar.rows.count, 1)
        XCTAssertEqual(fastRadar.rows.first?.model, "GPT-6 Astra medium")
        XCTAssertEqual(fastRadar.rows.first?.e2e?.range, "69.14 → 40.69")
        XCTAssertEqual(fastRadar.rows.first?.ttft?.value, "缩短 31.7%")
        XCTAssertEqual(fastRadar.rows.first?.tps?.label, "输出速度 (tokens/s)")
        XCTAssertEqual(fastRadar.summary.map(\.label), ["总耗时 (秒)", "首字等待 (秒)", "输出速度 (tokens/s)"])
        XCTAssertEqual(fastRadar.summary.map(\.value), ["缩短 41.1%", "缩短 31.7%", "提升 58.9%"])
        XCTAssertEqual(fastRadar.method, "三个模型均为 medium；每模型使用三组独立 Standard/Fast 配对。")
    }

    func testBuildsFastRadarMethodFromCurrentDefinitionList() throws {
        let html = """
        <html><head>
          <title>10月14日 Sol medium: IQ指数 110.3, 81/112, 费用 $7.3, 耗时 34分钟, cache命中率 97.2%</title>
        </head><body>
          <section class="fast-radar" id="fast-radar" aria-label="Fast 加速雷达">
            <div class="fast-radar-head"><h2>Fast 加速雷达</h2>
              <div class="fast-radar-meta"><span>10月14日 12:28</span><span>GPT-6.1 Sol · medium</span></div>
            </div>
            <div class="fast-radar-cards">
              <article class="fast-radar-card">
                <h3>GPT-6.1 Sol medium<span class="fast-radar-new">NEW</span><small>3/3 组有效配对</small></h3>
                <dl>
                  <div class="fast-radar-metric" data-fast-metric="e2e_seconds"><dt>总耗时 <small>(秒)</small></dt><dd class="fast-radar-pair"><span>52.63</span> → <span>35.96</span></dd><dd class="fast-radar-change">缩短 31.7%</dd></div>
                  <div class="fast-radar-metric" data-fast-metric="ttft_seconds"><dt>首字等待 <small>(秒)</small></dt><dd class="fast-radar-pair"><span>9.16</span> → <span>6.86</span></dd><dd class="fast-radar-change">缩短 25.1%</dd></div>
                  <div class="fast-radar-metric" data-fast-metric="tps"><dt>输出速度 <small>(token/秒)</small></dt><dd class="fast-radar-pair"><span>47.73</span> → <span>71.24</span></dd><dd class="fast-radar-change">提升 49.3%</dd></div>
                </dl>
              </article>
            </div>
            <details class="fast-method-details"><summary>短上下文下测试 · 方法与边界</summary><dl>
              <div><dt>环境与档位</dt><dd>通过 Codex app-server 测量，均为 medium。</dd></div>
              <div><dt>次数与顺序</dt><dd>每个模型 3 组完整配对、6 次样本。</dd></div>
            </dl><p><a href="data/fast-radar-method.json">查看完整指标</a></p></details>
          </section>
        </body></html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(html)

        XCTAssertEqual(current.fastRadar?.rows.first?.model, "GPT-6.1 Sol medium")
        XCTAssertEqual(
            current.fastRadar?.method,
            "环境与档位：通过 Codex app-server 测量，均为 medium。\n次数与顺序：每个模型 3 组完整配对、6 次样本。"
        )
    }

    func testBuildsFastRadarFromTierTableCards() throws {
        let html = """
        <html><head>
          <title>10月18日 Astra medium: IQ指数 109.0, 81/112, 费用 $7.3, 耗时 34分钟, cache命中率 97.2%</title>
        </head><body>
          <section class="fast-radar" id="fast-radar" aria-label="Fast 加速雷达">
            <div class="fast-radar-head"><h2>Fast 加速雷达</h2>
              <div class="fast-radar-meta"><span>10月18日 05:32</span><span>短上下文下测试</span></div>
            </div>
            <div class="fast-radar-cards">
              <article class="fast-radar-card" data-fast-current-model="astra">
                <h3>GPT-6 Astra <span class="fast-radar-new">NEW</span><small>medium · 短上下文下测试</small></h3>
                <table class="fast-tier-table" data-fast-tier-table>
                  <thead><tr><th>指标</th><th data-fast-tier-header="standard">Standard</th><th data-fast-tier-header="fast">Fast</th><th data-fast-tier-header="ultrafast">Ultrafast</th></tr></thead>
                  <tbody>
                    <tr><th scope="row">总耗时（秒）</th><td data-fast-tier="standard" data-fast-metric="e2e_seconds">36.31</td><td data-fast-tier="fast" data-fast-metric="e2e_seconds">20.28</td><td data-fast-tier="ultrafast" data-fast-metric="e2e_seconds">7.32</td></tr>
                    <tr><th scope="row">首字等待（秒）</th><td data-fast-tier="standard" data-fast-metric="ttft_seconds">5.44</td><td data-fast-tier="fast" data-fast-metric="ttft_seconds">3.33</td><td data-fast-tier="ultrafast" data-fast-metric="ttft_seconds">3.18</td></tr>
                    <tr><th scope="row">输出速度（token/s）</th><td data-fast-tier="standard" data-fast-metric="tps">67.21</td><td data-fast-tier="fast" data-fast-metric="tps">122.34</td><td data-fast-tier="ultrafast" data-fast-metric="tps">526.87</td></tr>
                  </tbody>
                </table>
              </article>
            </div>
            <details class="fast-method-details"><summary>短上下文下测试 · 方法与边界</summary><dl>
              <div><dt>环境与档位</dt><dd>通过 Codex app-server 测量，均为 medium。</dd></div>
              <div><dt>适用范围</dt><dd>小样本结果不代表稳定加速承诺。</dd></div>
            </dl></details>
          </section>
        </body></html>
        """

        let current = try CodexRadarClient.currentFromHomepageHTML(html)
        let fastRadar = try XCTUnwrap(current.fastRadar)

        XCTAssertEqual(fastRadar.rows.count, 1)
        XCTAssertEqual(fastRadar.rows.first?.model, "GPT-6 Astra")
        XCTAssertEqual(fastRadar.rows.first?.e2e?.label, "总耗时（秒）")
        XCTAssertEqual(fastRadar.rows.first?.e2e?.range, "36.31 → 20.28")
        XCTAssertEqual(fastRadar.rows.first?.e2e?.value, "缩短 44.1%")
        XCTAssertEqual(fastRadar.rows.first?.ttft?.value, "缩短 38.8%")
        XCTAssertEqual(fastRadar.rows.first?.tps?.value, "提升 82.0%")
        XCTAssertEqual(
            fastRadar.summary.map(\.value),
            ["缩短 44.1%", "缩短 38.8%", "提升 82.0%"]
        )
        XCTAssertTrue(fastRadar.method?.contains("小样本结果不代表稳定加速承诺") == true)
    }

    func testMergesHomepageIQWhenCurrentPayloadOmitsModelIQ() throws {
        let current = try JSONDecoder().decode(RadarCurrent.self, from: Data(currentWithoutIQJSON.utf8))
        let merged = try CodexRadarClient.currentByMergingHomepageModelIQ(
            current,
            html: homepageDotDateHTML,
            checkedAt: Date(timeIntervalSince1970: 1_782_762_000)
        )

        XCTAssertTrue(merged.windowOpen)
        XCTAssertEqual(merged.status, "community_confirmed")
        XCTAssertEqual(merged.recommendedAction, "reset_completed")
        XCTAssertEqual(merged.lastWindow?.status, "community_confirmed")
        XCTAssertEqual(merged.modelIQ?.latest?.date, "2026-06-29-pm")
        XCTAssertEqual(merged.modelIQ?.latest?.model, "GPT-5.5")
        XCTAssertEqual(merged.modelIQ?.latest?.reasoningEffort, "xhigh")
        XCTAssertEqual(merged.modelIQ?.latest?.iqScore, 75)
        XCTAssertEqual(merged.modelIQ?.latestRows.map(\.label), [
            "GPT-5.5 xhigh",
            "GPT-5.5 high",
            "GPT-5.4 high"
        ])
        XCTAssertEqual(merged.modelIQ?.latestRows.compactMap { $0.snapshot.iqScore }, [75, 87.5, 75])
    }

    func testDashboardMapsCompoundPredictionLevels() throws {
        let prediction = try JSONDecoder().decode(RadarPrediction.self, from: Data("""
        {
          "level": "medium_low",
          "probability_24h": 0.15,
          "probability_48h": 0.31,
          "updated_at": "2026-06-21T10:00:00+08:00"
        }
        """.utf8))
        let state = DashboardState(prediction: prediction)

        XCTAssertEqual(state.predictionLevelLabel, "中低")
    }
}

private let currentJSON = """
{
  "schema_version": "1.0",
  "checked_at": "2026-06-04T17:08:27.638865+08:00",
  "status": "none",
  "window_open": false,
  "recommended_action": "wait",
  "last_window": {
    "id": "codex-speed-window-2026-06-04-codex",
    "title": "Codex 可靠性事故补偿重置",
    "status": "closed",
    "opened_at": "2026-06-04T08:25:58+08:00",
    "closed_at": "2026-06-04T08:25:58+08:00",
    "window_minutes": 0,
    "window_human": "无窗",
    "scope": "所有付费计划",
    "summary": "Tibo 表示过去 24 小时内有三次影响 Codex 可靠性的小事故，并已为所有付费计划重置 Codex 使用限制。",
    "sources": [{ "type": "window_closed", "url": "https://x.com/thsottiaux/status/2062329981548802523" }]
  },
  "prediction": {
    "level": "low",
    "probability_24h": 0.11,
    "probability_48h": 0.2,
    "should_notify": false
  }
}
"""

private let homepageHTML = """
<!doctype html>
<html>
<body>
<p>Tibo 的重置机制已转向“重置卡手工重置”，原重置预测、速蹬窗口提醒和历史窗口已下架。</p>
<section class="site-announcement" aria-label="雷达规划公告">
  <span>公告 📣</span>
  <p>Polymarket GPT-5.6 具体发布日期概率：July 9 <strong class="site-announcement-odds">72%</strong>，July 10 <strong class="site-announcement-odds">8.1%</strong>。 <a class="site-announcement-source" href="https://polymarket.com/event/gpt-5pt6-released-onptptpt-20260623051439980" target="_blank" rel="noreferrer">来源：Polymarket ↗</a><br><span class="site-announcement-updated">数据更新时间 2026-07-07 08:49:36 北京时间</span></p>
</section>
<section class="community-knowledge" aria-label="Codex 社区知识分享">
  <div class="community-knowledge-grid">
    <article class="community-knowledge-card">
      <div class="community-knowledge-card-main">
        <h2>重置卡过期时间自查</h2>
      </div>
      <code class="site-announcement-prompt community-knowledge-prompt" data-site-announcement-prompt hidden>帮我用本机 Codex 凭证查一下 rate-limit reset credits，读取 ~/.codex/auth.json 里的 tokens.access_token
要求:
1. 如果 401，说明是凭证失效或没带对 Authorization header
2. 不要打印 access_token、refresh_token、cookie 或完整唯一 ID</code>
    </article>
  </div>
</section>
<section class="reset-judgement" aria-label="重置雷达研判">
  <div class="reset-judgement-head">
    <div>
      <span>重置雷达</span>
      <h2>重置雷达研判 <em>7月3日08:08研判</em></h2>
    </div>
    <strong>发卡路径占优</strong>
  </div>
  <div class="reset-judgement-grid">
    <article class="reset-judgement-card reset-judgement-card-high">
      <span>发重置卡</span>
      <strong>高 · 基本已触发</strong>
      <p>Tibo 最新回复明确说 reset 应该在用户的 little piggy bank 里，并且 it is for everyone。</p>
    </article>
    <article class="reset-judgement-card reset-judgement-card-low">
      <span>硬重置</span>
      <strong>低到中低</strong>
      <p>硬重置会直接改写所有人的当前额度窗口，短期更可能发卡而不是全员额度周期清零。</p>
    </article>
  </div>
  <ul class="reset-judgement-reasons">
    <li>官方信号强：Tibo 最新回复说 reset 应在 little piggy bank 里，并且人人都有。</li>
    <li>社区反证仍在：本轮仍有人反馈 reset 按钮消失、未收到 banked reset。</li>
  </ul>
</section>
<svg>
<title>6月13日 GPT-5.5 xhigh: IQ指数 87.5, 7/12, 费用 $42.41, 耗时 170分钟, cache命中率 94.5%</title>
<title>6月14日 GPT-5.4 xhigh: IQ指数 75.0, 6/12, 费用 $21.33, 耗时 206分钟, cache命中率 95.7%</title>
<title>6月14日 GPT-5.5 xhigh: IQ指数 62.5, 5/12, 费用 $37.59, 耗时 183分钟, cache命中率 94.3%</title>
</svg>
</body>
</html>
"""

private let currentResetJudgementHTML = """
<!doctype html>
<html>
<body>
<section class="reset-judgement" aria-label="重置雷达">
  <div class="reset-judgement-head">
    <div>
      <h2>重置雷达 <em>事件更新 7月29日 13:42</em></h2>
    </div>
    <strong>官方源快车</strong>
  </div>
  <div class="reset-judgement-grid">
    <article class="reset-judgement-card" data-reset-track="banked_reset" data-reset-track-state="not_announced">
      <div class="reset-judgement-card-head">
        <span>发重置卡</span>
        <em class="reset-judgement-state">未宣布</em>
      </div>
      <strong>本轮是直接重置</strong>
      <p>本轮官方信号指向直接用量重置，不代表新增可储存的 banked reset。</p>
    </article>
    <article class="reset-judgement-card" data-reset-track="hard_reset" data-reset-track-state="completed">
      <div class="reset-judgement-card-head">
        <span>硬重置</span>
        <em class="reset-judgement-state">已落地</em>
      </div>
      <strong>官方重置完成</strong>
      <p>7月29日 12:09，Tibo 确认直接用量重置已完成；当前没有开启的速蹬窗口。</p>
    </article>
  </div>
</section>
<svg>
  <title>7月29日 GPT-5.6 Sol max: IQ指数 103.1, 77/112, 费用 $9.63, 耗时 33分钟, cache命中率 97.5%</title>
</svg>
</body>
</html>
"""

private let homepageDotDateHTML = """
<!doctype html>
<html>
<body>
<svg>
<title>6.29_am GPT-5.5 xhigh: IQ指数 87.5, 7/12, 费用 $42.61, 耗时 156分钟, cache命中率 93.4%</title>
<title>6.29_pm GPT-5.5 xhigh: IQ指数 75.0, 6/12, 费用 $42.00, 耗时 204分钟, cache命中率 95.2%</title>
<title>6.29_pm GPT-5.5 high: IQ指数 87.5, 7/12, 费用 $26.31, 耗时 109分钟, cache命中率 93.8%</title>
<title>6.29_pm GPT-5.4 high: IQ指数 75.0, 6/12, 费用 $15.60, 耗时 154分钟, cache命中率 93.7%</title>
</svg>
</body>
</html>
"""

private let predictionJSON = """
{
  "schema_version": "1.0",
  "level": "low",
  "probability_24h": 0.11,
  "probability_48h": 0.2,
  "should_notify": false,
  "expected_window": "未来 24-48 小时",
  "reasoning_summary": "当前无官方开启窗口。",
  "updated_at": "2026-06-04T17:08:27+08:00"
}
"""

private let modelIQJSON = """
{
  "schema_version": "1.0",
  "updated_at": "2026-06-04T17:08:27+08:00",
  "latest": {
    "date": "2026-06-04",
    "label": "Daily DeepSWE 12-task probe 2026-06-04",
    "model": "gpt-5.5",
    "reasoning_effort": "xhigh",
    "tasks": 12,
    "valid_tasks": 12,
    "passed": 6,
    "failed": 6,
    "pass_rate": 0.5,
    "baseline_pass_rate": 0.666667,
    "iq_score": 62.5,
    "status": "red",
    "wall_seconds": 2818,
    "input_tokens": 38991839,
    "cached_input_tokens": 37026944,
    "output_tokens": 386860,
    "cost_usd": 39.94
  },
  "comparisons": {
    "gpt_55_high": {
      "label": "GPT-5.5 high",
      "model": "gpt-5.5",
      "reasoning_effort": "high",
      "latest": {
        "date": "2026-06-04",
        "model": "gpt-5.5",
        "reasoning_effort": "high",
        "tasks": 12,
        "valid_tasks": 12,
        "passed": 6,
        "iq_score": 75,
        "status": "red"
      }
    },
    "gpt_54_high": {
      "label": "GPT-5.4 high",
      "model": "gpt-5.4",
      "reasoning_effort": "high",
      "latest": {
        "date": "2026-06-04",
        "model": "gpt-5.4",
        "reasoning_effort": "high",
        "tasks": 12,
        "valid_tasks": 12,
        "passed": 7,
        "iq_score": 87.5,
        "status": "yellow"
      }
    }
  },
  "quota_radar": {
    "date": "2026-07-01-am",
    "updated_at": "2026-06-30T22:27:57Z",
    "basis_date": "2026-07-01-am",
    "basis_window_label": "7d",
    "cost_usd": 132.690071,
    "total_tokens": 176492670,
    "rows": [
      { "tier": "20x Pro", "basis": "measured 7d", "five_h": 276.44, "seven_d": 1658.63 },
      { "tier": "5x Pro", "basis": "model /4", "five_h": 69.11, "seven_d": 414.66 },
      { "tier": "Plus", "basis": "model /20", "five_h": 13.82, "seven_d": 82.93 }
    ],
    "trend": [
      { "date": "2026-06-30-pm", "five_h_20x": 272.38, "seven_d_20x": 1634.28 },
      { "date": "2026-07-01-am", "five_h_20x": 276.44, "seven_d_20x": 1658.63 }
    ]
  }
}
"""

private let distributedModelIQJSON = """
{
  "updated_at": "2026-07-17T14:35:21+08:00",
  "data_source": {
    "type": "distributed_community_runs",
    "url": "https://deng.codexradar.com",
    "checked_at": "2026-07-17T14:35:21+08:00",
    "valid_cells": 984
  },
  "latest": {
    "date": "2026-07-17T14:35:21+08:00",
    "model": "gpt-5.6-sol",
    "reasoning_effort": "max",
    "score": 105.1,
    "status": "green",
    "passed": 76,
    "tasks": 109,
    "valid_tasks": 109,
    "wall_seconds": 241659,
    "wall_time_human": "67小时8分",
    "average_task_seconds": 2217.055,
    "average_task_time_human": "37分钟",
    "cost_usd": 1047.309802,
    "average_cost_usd": 9.608347,
    "cost_usd_basis": "total_selected_tasks"
  },
  "comparisons": {
    "gpt_56_sol_high": {
      "label": "GPT-5.6 Sol high",
      "model": "gpt-5.6-sol",
      "reasoning_effort": "high",
      "latest": { "score": 89.8, "passed": 62, "tasks": 104, "model": "gpt-5.6-sol", "reasoning_effort": "high" }
    },
    "gpt_56_terra_max": {
      "label": "GPT-5.6 Terra max",
      "model": "gpt-5.6-terra",
      "reasoning_effort": "max",
      "latest": { "score": 95.7, "passed": 54, "tasks": 85, "model": "gpt-5.6-terra", "reasoning_effort": "max" }
    },
    "gpt_56_luna_high": {
      "label": "GPT-5.6 Luna high",
      "model": "gpt-5.6-luna",
      "reasoning_effort": "high",
      "latest": { "score": 62.5, "passed": 34, "tasks": 82, "model": "gpt-5.6-luna", "reasoning_effort": "high" }
    },
    "gpt_55_high_distributed": {
      "label": "GPT-5.5 high",
      "model": "gpt-5.5",
      "reasoning_effort": "high",
      "latest": { "score": 84.9, "passed": 62, "tasks": 110, "model": "gpt-5.5", "reasoning_effort": "high" }
    }
  }
}
"""

private let intelligenceEfficiencyJSON = """
{
  "schema": 2,
  "type": "distributed_intelligence_efficiency",
  "source_updated_at": "2026-07-22T10:02:00+08:00",
  "points": [
    {
      "model": "gpt-5.6-sol",
      "effort": "max",
      "iq": 104.5,
      "passed": 78,
      "valid_tasks": 112,
      "average_price_usd": 9.2,
      "average_minutes": 36.0,
      "latest_graded_at": "2026-07-22T02:01:00+00:00"
    },
    {
      "model": "gpt-5.6-sol",
      "effort": "ultra",
      "iq": 97.8,
      "passed": 73,
      "valid_tasks": 112,
      "average_price_usd": 25.9,
      "average_minutes": 56.0,
      "latest_graded_at": "2026-07-22T01:58:00+00:00"
    },
    {
      "model": "gpt-5.6-luna",
      "effort": "low",
      "iq": 8.0,
      "passed": 6,
      "valid_tasks": 112,
      "average_price_usd": 0.2,
      "average_minutes": 8.0,
      "latest_graded_at": "2026-07-22T01:55:00+00:00"
    }
  ]
}
"""

private let modelRatingsJSON = """
{
  "ok": true,
  "day": "2026-06-15",
  "timezone": "Asia/Shanghai",
  "refresh_seconds": 60,
  "updated_at": "2026-06-15T02:02:03.291Z",
  "models": [
    {
      "id": "gpt-5.5-xhigh",
      "label": "GPT-5.5 xhigh",
      "group": "GPT-5.5",
      "average": 9.4,
      "count": 10
    },
    {
      "id": "gpt-5.4-high",
      "label": "GPT-5.4 high",
      "group": "GPT-5.4",
      "average": 8.1,
      "count": 4
    }
  ],
  "source": "cache",
  "my_scores": {}
}
"""

private let currentV2JSON = """
{
  "schema_version": "2.0",
  "service": "codex-reset-radar",
  "monitored_at": "2026-06-08T10:52:35.324184+08:00",
  "window_open": false,
  "status": "none",
  "recommended_action": "wait",
  "window": {
    "open": false,
    "status": "none",
    "action": "wait",
    "message": "当前没有开启的速蹬窗口",
    "title": "Codex 可靠性事故补偿重置",
    "scope": "所有付费计划",
    "opened_at": null,
    "closed_at": "2026-06-04T08:25:58+08:00",
    "source_url": "https://x.com/thsottiaux/status/2062329981548802523"
  },
  "prediction": {
    "level": "low",
    "probability_24h": 0.17,
    "probability_48h": 0.27,
    "expected_window": "未来 24-48 小时",
    "summary": "官方关注点集中在个人 10X 用量奖励。",
    "updated_at": "2026-06-08T10:52:35.082583+08:00"
  },
  "recent_windows": [
    {
      "id": "codex-speed-window-2026-06-04-codex",
      "title": "Codex 可靠性事故补偿重置",
      "status": "closed",
      "opened_at": "2026-06-04T08:25:00+08:00",
      "closed_at": "2026-06-04T08:25:00+08:00",
      "window_minutes": 0,
      "window_human": "无窗",
      "scope": "所有付费计划",
      "summary": "Tibo 表示过去 24 小时内有三次影响 Codex 可靠性的小事故。",
      "source_url": "https://x.com/thsottiaux/status/2062329981548802523"
    }
  ],
  "model_iq": {
    "latest": {
      "date": "2026-06-08",
      "score": 62.5,
      "status": "red",
      "passed": 5,
      "tasks": 12,
      "model": "gpt-5.5",
      "reasoning_effort": "xhigh",
      "valid_tasks": 12,
      "wall_seconds": 2605
    }
  }
}
"""

private let currentWithoutIQJSON = """
{
  "schema_version": "2.0",
  "service": "codex-reset-radar",
  "monitored_at": "2026-06-30T09:58:33.409085+08:00",
  "window_open": true,
  "status": "community_confirmed",
  "recommended_action": "reset_completed",
  "window": {
    "open": true,
    "status": "community_confirmed",
    "action": "reset_completed",
    "message": "社区反馈已完成重置",
    "title": "Codex 用量限制重置",
    "scope": "Codex 用户",
    "opened_at": "2026-06-30T07:39:41+08:00",
    "closed_at": null,
    "source_url": "https://x.com/thsottiaux/status/2071740419030053227"
  },
  "prediction": {
    "level": "high",
    "probability_24h": 0.4,
    "probability_48h": 0.53,
    "updated_at": "2026-06-30T05:17:30.069406+08:00"
  }
}
"""

private final class RadarInsightsURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(
                self,
                didFailWithError: URLError(.resourceUnavailable)
            )
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(
                self,
                didReceive: response,
                cacheStoragePolicy: .notAllowed
            )
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

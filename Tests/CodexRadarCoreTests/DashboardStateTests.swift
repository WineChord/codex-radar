import XCTest
@testable import CodexRadarCore

final class DashboardStateTests: XCTestCase {
    func testInitialStateWaitsWithoutInventingData() {
        let state = DashboardState()
        XCTAssertFalse(state.hasData)
        XCTAssertEqual(state.actionLabel, "等待")
    }

    func testQuotaIsReadyWhileOtherSourcesAreStillLoading() throws {
        let state = DashboardState(rateLimits: try quota(usedPercent: 0))
        XCTAssertTrue(state.hasData)
        XCTAssertEqual(state.actionLabel, "就绪")
        XCTAssertEqual(state.rateLimits?.weeklyRemainingPercent, 100)
    }

    func testFailureWithoutDataIsUnavailable() {
        for state in [DashboardState(lastError: "Unavailable"), DashboardState(rateLimitError: "Unavailable")] {
            XCTAssertFalse(state.hasData)
            XCTAssertEqual(state.actionLabel, "数据暂不可用")
        }
    }

    func testRetainedQuotaStaysReadableDuringRefreshFailure() throws {
        let state = DashboardState(rateLimits: try quota(usedPercent: 25), rateLimitError: "Unavailable")
        XCTAssertTrue(state.hasCachedQuota)
        XCTAssertEqual(state.actionLabel, "就绪")
        XCTAssertEqual(state.rateLimits?.weeklyRemainingPercent, 75)
    }

    func testQuotaLimitKeepsPriorityOverReady() throws {
        let state = DashboardState(rateLimits: try quota(usedPercent: 100))
        XCTAssertTrue(state.hasData)
        XCTAssertEqual(state.actionLabel, "本机限额中")
    }

    func testModelIQIsReadyWithoutQuotaAndEmptyIQStillWaits() throws {
        let populated = try JSONDecoder().decode(ModelIQEnvelope.self, from: Data(#"{"latest":{"iq_score":108,"status":"green"}}"#.utf8))
        let empty = try JSONDecoder().decode(ModelIQEnvelope.self, from: Data(#"{}"#.utf8))
        XCTAssertEqual(DashboardState(modelIQ: populated).actionLabel, "就绪")
        XCTAssertEqual(DashboardState(modelIQ: empty).actionLabel, "等待")
    }

    private func quota(usedPercent: Int) throws -> RateLimitDashboard {
        let data = Data("""
        {"rateLimits":{"limitId":"codex","primary":{"usedPercent":\(usedPercent),"windowDurationMins":10080,"resetsAt":2000000000},"planType":"pro"}}
        """.utf8)
        return RateLimitDashboard(response: try JSONDecoder().decode(RateLimitResponse.self, from: data))
    }
}

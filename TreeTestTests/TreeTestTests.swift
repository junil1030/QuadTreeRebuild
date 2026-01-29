//
//  TreeTestTests.swift
//  TreeTestTests
//
//  Created by 서준일 on 1/29/26.
//

import Testing
@testable import TreeTest

struct TreeTestTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

}

// MARK: - QuadTree Performance Tests

struct QuadTreePerformanceTests {

    @Test("QuadTree 성능 테스트 - 전체 시나리오")
    func testAllScenarios() async throws {
        let manager = QuadTreePerformanceTestManager()
        let results = manager.runAllTests()

        // 모든 테스트가 완료되었는지 확인
        #expect(results.count == 8) // 4개 비율 × 2개 전략 = 8개 결과

        // 각 비율별로 결과가 있는지 확인
        for ratio in [30, 50, 70, 90] {
            let ratioResults = results.filter { $0.deleteRatio == ratio }
            #expect(ratioResults.count == 2) // 각 비율당 2개 전략
        }

        // 결과 출력
        print("\n=== 테스트 결과 요약 ===")
        for result in results {
            print(result.description)
        }
    }

    @Test("QuadTree 성능 테스트 - 30% 삭제")
    func test30PercentDelete() async throws {
        let manager = QuadTreePerformanceTestManager()
        let results = manager.runAllTests().filter { $0.deleteRatio == 30 }

        #expect(results.count == 2)

        for result in results {
            print("\(result.strategy.rawValue): \(result.executionTime)초")
        }
    }

    @Test("QuadTree 성능 테스트 - 50% 삭제")
    func test50PercentDelete() async throws {
        let manager = QuadTreePerformanceTestManager()
        let results = manager.runAllTests().filter { $0.deleteRatio == 50 }

        #expect(results.count == 2)

        for result in results {
            print("\(result.strategy.rawValue): \(result.executionTime)초")
        }
    }

    @Test("QuadTree 성능 테스트 - 70% 삭제")
    func test70PercentDelete() async throws {
        let manager = QuadTreePerformanceTestManager()
        let results = manager.runAllTests().filter { $0.deleteRatio == 70 }

        #expect(results.count == 2)

        for result in results {
            print("\(result.strategy.rawValue): \(result.executionTime)초")
        }
    }

    @Test("QuadTree 성능 테스트 - 90% 삭제")
    func test90PercentDelete() async throws {
        let manager = QuadTreePerformanceTestManager()
        let results = manager.runAllTests().filter { $0.deleteRatio == 90 }

        #expect(results.count == 2)

        for result in results {
            print("\(result.strategy.rawValue): \(result.executionTime)초")
        }
    }
}

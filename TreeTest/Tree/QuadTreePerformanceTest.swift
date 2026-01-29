//
//  QuadTreePerformanceTest.swift
//  TreeTest
//
//  Created by 서준일 on 1/29/26.
//

import Foundation
import CoreLocation

// MARK: - Test Result Models

struct PerformanceTestResult: Identifiable {
    let id = UUID()
    let deleteRatio: Int // 30, 50, 70, 90
    let strategy: Strategy
    let executionTime: TimeInterval
    let dataCount: Int

    enum Strategy: String {
        case partialUpdate = "부분 업데이트"
        case fullRebuild = "전체 재빌드"
    }

    var description: String {
        "\(deleteRatio)% - \(strategy.rawValue): \(String(format: "%.4f", executionTime))초"
    }
}

// MARK: - Performance Test Manager

final class QuadTreePerformanceTestManager {

    // MARK: - Configuration

    private let totalDataCount = 20_000
    private let deleteRatios = [30, 50, 70, 90]

    // 한국 지도 범위 (대략적)
    private let koreaBox = QuadBox(
        xMin: 124.0,
        yMin: 33.0,
        xMax: 132.0,
        yMax: 39.0
    )

    // MARK: - Test Execution

    /// 모든 시나리오 테스트 실행
    func runAllTests() -> [PerformanceTestResult] {
        var results: [PerformanceTestResult] = []

        print("=== QuadTree 성능 테스트 시작 ===")
        print("총 데이터: \(totalDataCount)개")
        print("")

        for ratio in deleteRatios {
            print("[\(ratio)% 삭제 시나리오]")

            // 전략 1: 부분 업데이트
            let partialResult = testPartialUpdate(deleteRatio: ratio)
            results.append(partialResult)
            print("  부분 업데이트: \(String(format: "%.4f", partialResult.executionTime))초")

            // 전략 2: 전체 재빌드
            let rebuildResult = testFullRebuild(deleteRatio: ratio)
            results.append(rebuildResult)
            print("  전체 재빌드: \(String(format: "%.4f", rebuildResult.executionTime))초")

            let faster = partialResult.executionTime < rebuildResult.executionTime ? "부분 업데이트" : "전체 재빌드"
            let diff = abs(partialResult.executionTime - rebuildResult.executionTime)
            print("  → \(faster)가 \(String(format: "%.4f", diff))초 빠름")
            print("")
        }

        print("=== 테스트 완료 ===")

        return results
    }

    // MARK: - Strategy 1: Partial Update

    private func testPartialUpdate(deleteRatio: Int) -> PerformanceTestResult {
        // 1. 초기 데이터 생성 및 트리 구축
        let initialData = generateTestData(count: totalDataCount)
        let tree = QuadTree(points: initialData, capacity: 32, maxDepth: 15)

        // 2. 삭제할 데이터와 유지할 데이터 분리
        let deleteCount = (totalDataCount * deleteRatio) / 100
        let idsToDelete = Array(initialData.prefix(deleteCount).map { $0.id })

        // 3. 새로 추가할 데이터 생성
        let newData = generateTestData(count: deleteCount, startId: totalDataCount)

        // 4. 성능 측정 시작
        let startTime = CFAbsoluteTimeGetCurrent()

        // 삭제
        tree.remove(ids: idsToDelete)

        // 추가
        for point in newData {
            tree.insert(point)
        }

        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime

        // 5. 검증
        let finalCount = tree.count()
        assert(finalCount == totalDataCount, "데이터 개수가 일치하지 않음: \(finalCount)")

        return PerformanceTestResult(
            deleteRatio: deleteRatio,
            strategy: .partialUpdate,
            executionTime: executionTime,
            dataCount: totalDataCount
        )
    }

    // MARK: - Strategy 2: Full Rebuild

    private func testFullRebuild(deleteRatio: Int) -> PerformanceTestResult {
        // 1. 초기 데이터 생성
        let initialData = generateTestData(count: totalDataCount)

        // 2. 유지할 데이터와 새 데이터 준비
        let deleteCount = (totalDataCount * deleteRatio) / 100
        let retainedData = Array(initialData.dropFirst(deleteCount)) // 유지되는 데이터
        let newData = generateTestData(count: deleteCount, startId: totalDataCount) // 새 데이터

        // 3. 최종 데이터셋 (유지 + 새 데이터)
        let finalData = retainedData + newData

        // 4. 성능 측정 시작
        let startTime = CFAbsoluteTimeGetCurrent()

        // 새로운 트리 생성
        let tree = QuadTree(points: finalData, capacity: 32, maxDepth: 15)

        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime

        // 5. 검증
        let finalCount = tree.count()
        assert(finalCount == totalDataCount, "데이터 개수가 일치하지 않음: \(finalCount)")

        return PerformanceTestResult(
            deleteRatio: deleteRatio,
            strategy: .fullRebuild,
            executionTime: executionTime,
            dataCount: totalDataCount
        )
    }

    // MARK: - Test Data Generation

    /// 테스트용 Point 데이터 생성
    private func generateTestData(count: Int, startId: Int = 0) -> [Point] {
        var points: [Point] = []

        let lonRange = koreaBox.xMax - koreaBox.xMin
        let latRange = koreaBox.yMax - koreaBox.yMin

        for i in 0..<count {
            let id = "marker_\(startId + i)"

            // 랜덤 좌표 생성 (한국 범위 내)
            let lon = koreaBox.xMin + Double.random(in: 0...1) * lonRange
            let lat = koreaBox.yMin + Double.random(in: 0...1) * latRange

            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            let point = Point(id: id, coordinate: coordinate)

            points.append(point)
        }

        return points
    }
}

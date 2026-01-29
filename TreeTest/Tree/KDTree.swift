//
//  KDTree.swift
//  TreeTest
//
//  Created by 서준일 on 1/29/26.
//

import Foundation
import CoreLocation
import OSLog

final class KDTree {
    // MARK: - Node

    private class Node {
        let point: Point
        var left: Node?
        var right: Node?

        init(point: Point) {
            self.point = point
        }
    }

    // MARK: - Properties

    private var root: Node?
    private let allPoints: [Point]  // 전체 boundary 조회용

    // MARK: - Initialization

    /// KDTree 초기화 및 구축
    /// - Parameter points: 삽입할 점들
    init(points: [Point]) {
        self.allPoints = points

        guard !points.isEmpty else {
            self.root = nil
            return
        }

        // 트리 구축
        self.root = buildTree(points: points, depth: 0)
    }

    // MARK: - Tree Construction

    /// 재귀적으로 KD-Tree 구축
    /// - Parameters:
    ///   - points: 현재 노드에 포함될 점들
    ///   - depth: 현재 깊이 (축 결정에 사용)
    /// - Returns: 구축된 노드
    private func buildTree(points: [Point], depth: Int) -> Node? {
        guard !points.isEmpty else { return nil }

        // 단일 점이면 리프 노드 생성
        if points.count == 1 {
            return Node(point: points[0])
        }

        // 축 결정: depth % 2 (0 = longitude, 1 = latitude)
        let axis = depth % 2

        // 중위값으로 정렬
        let sortedPoints = points.sorted { p1, p2 in
            if axis == 0 {
                return p1.longitude < p2.longitude
            } else {
                return p1.latitude < p2.latitude
            }
        }

        // 중간 점을 분할 기준으로 선택
        let medianIndex = sortedPoints.count / 2
        let medianPoint = sortedPoints[medianIndex]

        // 노드 생성
        let node = Node(point: medianPoint)

        // 왼쪽 서브트리 (중위값보다 작은 값들)
        let leftPoints = Array(sortedPoints[0..<medianIndex])
        node.left = buildTree(points: leftPoints, depth: depth + 1)

        // 오른쪽 서브트리 (중위값보다 큰 값들)
        let rightPoints = Array(sortedPoints[(medianIndex + 1)...])
        node.right = buildTree(points: rightPoints, depth: depth + 1)

        return node
    }

    // MARK: - Utility Methods

    /// 트리에 저장된 전체 점 개수
    /// - Returns: 전체 점 개수
    func count() -> Int {
        return allPoints.count
    }

    /// 트리의 최대 깊이
    /// - Returns: 최대 깊이
    func depth() -> Int {
        return calculateDepth(node: root)
    }

    private func calculateDepth(node: Node?) -> Int {
        guard let node = node else { return 0 }
        let leftDepth = calculateDepth(node: node.left)
        let rightDepth = calculateDepth(node: node.right)
        return 1 + max(leftDepth, rightDepth)
    }
}

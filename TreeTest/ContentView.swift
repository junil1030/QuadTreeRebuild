//
//  ContentView.swift
//  TreeTest
//
//  Created by 서준일 on 1/29/26.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var viewModel = PerformanceTestViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 테스트 실행 버튼
                if viewModel.results.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)

                        Text("QuadTree 성능 테스트")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("20,000개 데이터 기준\n삭제 비율별 성능 비교")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button(action: {
                            viewModel.runTests()
                        }) {
                            Label("테스트 시작", systemImage: "play.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    // 결과 리스트
                    List {
                        ForEach([30, 50, 70, 90], id: \.self) { ratio in
                            Section {
                                let ratioResults = viewModel.results.filter { $0.deleteRatio == ratio }

                                ForEach(ratioResults) { result in
                                    ResultRow(result: result)
                                }

                                if ratioResults.count == 2 {
                                    ComparisonRow(results: ratioResults)
                                }
                            } header: {
                                Text("\(ratio)% 삭제 시나리오")
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("QuadTree 성능 테스트")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !viewModel.results.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button("재시작") {
                            viewModel.reset()
                        }
                    }
                }
            }
            .overlay {
                if viewModel.isRunning {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()

                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.white)

                            Text("테스트 실행 중...")
                                .font(.headline)
                                .foregroundStyle(.white)
                        }
                        .padding(30)
                        .background(.ultraThinMaterial)
                        .cornerRadius(16)
                    }
                }
            }
        }
    }
}

// MARK: - Result Row

struct ResultRow: View {
    let result: PerformanceTestResult

    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundStyle(iconColor)
                .frame(width: 24)

            Text(result.strategy.rawValue)
                .font(.body)

            Spacer()

            Text(String(format: "%.4f초", result.executionTime))
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }

    private var iconName: String {
        switch result.strategy {
        case .partialUpdate:
            return "arrow.triangle.2.circlepath"
        case .fullRebuild:
            return "arrow.clockwise.circle.fill"
        }
    }

    private var iconColor: Color {
        switch result.strategy {
        case .partialUpdate:
            return .blue
        case .fullRebuild:
            return .orange
        }
    }
}

// MARK: - Comparison Row

struct ComparisonRow: View {
    let results: [PerformanceTestResult]

    var body: some View {
        if let partial = results.first(where: { $0.strategy == .partialUpdate }),
           let rebuild = results.first(where: { $0.strategy == .fullRebuild }) {

            let faster = partial.executionTime < rebuild.executionTime ? "부분 업데이트" : "전체 재빌드"
            let diff = abs(partial.executionTime - rebuild.executionTime)
            let percentage = (diff / max(partial.executionTime, rebuild.executionTime)) * 100

            HStack {
                Image(systemName: "flag.checkered")
                    .foregroundStyle(.green)

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(faster)가 더 빠름")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text("\(String(format: "%.4f", diff))초 차이 (\(String(format: "%.1f", percentage))%)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(.vertical, 4)
        }
    }
}

// MARK: - ViewModel

@MainActor
class PerformanceTestViewModel: ObservableObject {
    @Published var results: [PerformanceTestResult] = []
    @Published var isRunning: Bool = false

    func runTests() {
        isRunning = true

        Task {
            // 백그라운드 스레드에서 실행
            let testResults = await Task.detached {
                let manager = QuadTreePerformanceTestManager()
                return manager.runAllTests()
            }.value

            // 메인 스레드에서 UI 업데이트
            await MainActor.run {
                self.results = testResults
                self.isRunning = false
            }
        }
    }

    func reset() {
        results = []
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}

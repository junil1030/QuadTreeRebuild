# QuadTree Performance Test

지도 앱에서 마커를 효율적으로 관리하기 위한 QuadTree 성능 테스트 프로젝트

## 📌 프로젝트 개요

지도 화면 이동 시 마커를 업데이트하는 두 가지 전략의 성능을 비교합니다:
- **전략 1**: 부분 업데이트 (삭제 후 삽입)
- **전략 2**: 전체 재빌드 (새로운 트리 생성)

## 🎯 테스트 시나리오

- **데이터 개수**: 20,000개 마커
- **삭제 비율**: 30%, 50%, 70%, 90%
- **좌표 범위**: 한국 지도 (위도 33-39, 경도 124-132)

### 시나리오 설명

화면 이동 시:
- 기존 마커 중 일부는 화면 밖으로 나감 (삭제 필요)
- 일부는 여전히 화면에 보임 (유지)
- 새로운 마커가 화면에 들어옴 (추가 필요)

예: 30% 삭제 시나리오
- 70% 마커 유지 (14,000개)
- 30% 마커 삭제 (6,000개)
- 30% 마커 추가 (6,000개)

## 📊 실험 결과

### 성능 비교 (단위: 초)

| 삭제 비율 | 부분 업데이트 | 전체 재빌드 | 성능 차이 |
|---------|-----------|----------|---------|
| 30% | 3.0801초 | 0.0206초 | **3.0595초 차이** |
| 50% | 4.9990초 | 0.0223초 | **4.9767초 차이** |
| 70% | 6.7539초 | 0.0231초 | **6.7308초 차이** |
| 90% | 6.9622초 | 0.0224초 | **6.9398초 차이** |

### 결론

> **전체 재빌드가 모든 시나리오에서 빠릅니다!**

부분 업데이트는 트리를 순회하며 개별 노드를 찾아 삭제하는 비용이 크지만, 전체 재빌드는 한 번에 모든 데이터를 삽입하여 트리를 구축하는 것이 훨씬 효율적입니다.

**권장사항**: 지도 화면 이동 시 항상 **전체 재빌드 방식** 사용

## 🛠 구현 내용

### QuadTree 기능

```swift
// 초기화
let tree = QuadTree(points: markers, capacity: 32, maxDepth: 15)

// 삽입
tree.insert(point)

// 삭제 (개별)
tree.remove(id: "marker_123")

// 삭제 (일괄)
tree.remove(ids: ["marker_1", "marker_2", "marker_3"])

// 초기화
tree.clear()

// 유틸리티
let count = tree.count()
let depth = tree.depth()
```

### 주요 파라미터

- `capacity`: 노드당 최대 점 개수 (기본값: 32)
- `maxDepth`: 최대 트리 깊이 (기본값: 15)
- `boundary`: QuadBox로 정의된 공간 영역

## 📱 앱 사용 방법

### 1. SwiftUI 앱 실행

1. Xcode에서 프로젝트 열기
2. 타겟 디바이스 선택 (iPad/iPhone)
3. Run (⌘R)
4. "테스트 시작" 버튼 클릭
5. 약 2분 대기 (로딩 인디케이터 표시)
6. 결과 확인

### 2. 단위 테스트 실행

```bash
# Xcode에서
Product → Test (⌘U)

# 터미널에서
xcodebuild test -project TreeTest.xcodeproj -scheme TreeTest -destination 'platform=macOS'
```

### 테스트 케이스

- `testAllScenarios()`: 전체 시나리오 실행
- `test30PercentDelete()`: 30% 삭제 시나리오
- `test50PercentDelete()`: 50% 삭제 시나리오
- `test70PercentDelete()`: 70% 삭제 시나리오
- `test90PercentDelete()`: 90% 삭제 시나리오

## 📂 프로젝트 구조

```
TreeTest/
├── TreeTest/
│   ├── Tree/
│   │   ├── QuadTree.swift                    # QuadTree 구현
│   │   ├── QuadTreePerformanceTest.swift     # 성능 테스트 매니저
│   │   └── Node/
│   │       ├── Point.swift                   # 마커 데이터 모델
│   │       └── QuadBox.swift                 # 공간 영역 모델
│   ├── ContentView.swift                     # SwiftUI 테스트 화면
│   └── TreeTestApp.swift
├── TreeTestTests/
│   └── TreeTestTests.swift                   # 단위 테스트
└── README.md
```

## 🔬 성능 측정 방식

### 부분 업데이트 (Strategy 1)

```swift
1. 기존 QuadTree 유지
2. 삭제할 마커 ID들을 찾아서 remove() 호출
3. 새로운 마커들을 insert() 호출
4. 시간 측정: 삭제 + 삽입 전체 시간
```

### 전체 재빌드 (Strategy 2)

```swift
1. 유지할 마커 + 새 마커를 배열로 준비
2. 새로운 QuadTree 생성 및 일괄 삽입
3. 시간 측정: 트리 생성 + 일괄 삽입 전체 시간
```

## 💡 기술 스택

- **Language**: Swift
- **Framework**: SwiftUI, Combine
- **Testing**: Swift Testing
- **Platform**: iOS, macOS
- **Minimum Deployment**: iOS 14.0+

## 📈 추가 실험 아이디어

- [ ] 데이터 개수별 성능 비교 (10K, 50K, 100K)
- [ ] capacity 값에 따른 성능 변화
- [ ] maxDepth 값에 따른 성능 변화
- [ ] 메모리 사용량 측정
- [ ] KD-Tree와 성능 비교

## 📝 라이선스

MIT License

## 👨‍💻 Author

서준일

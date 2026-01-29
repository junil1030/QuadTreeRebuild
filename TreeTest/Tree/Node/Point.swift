//
//  Point.swift
//  TreeTest
//
//  Created by 서준일 on 1/29/26.
//

import CoreLocation

struct Point {
    let id: String
    let coordinate: CLLocationCoordinate2D
    var latitude: Double { coordinate.latitude }
    var longitude: Double { coordinate.longitude }
}

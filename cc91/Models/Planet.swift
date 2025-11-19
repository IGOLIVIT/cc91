//
//  Planet.swift
//  cc91
//
//  Created on 2025-11-17.
//

import SwiftUI

enum PlanetType: String, Codable, CaseIterable {
    case mercury = "Mercury"
    case venus = "Venus"
    case earth = "Earth"
    case mars = "Mars"
    case jupiter = "Jupiter"
    case saturn = "Saturn"
    
    var color: Color {
        switch self {
        case .mercury: return Color.gray
        case .venus: return Color.orange.opacity(0.8)
        case .earth: return Color.blue
        case .mars: return Color.red.opacity(0.7)
        case .jupiter: return Color.orange
        case .saturn: return Color.yellow.opacity(0.8)
        }
    }
    
    var size: CGFloat {
        switch self {
        case .mercury: return 20
        case .venus: return 25
        case .earth: return 28
        case .mars: return 22
        case .jupiter: return 40
        case .saturn: return 35
        }
    }
}

struct Planet: Identifiable, Codable, Equatable {
    let id: UUID
    let type: PlanetType
    var currentOrbit: Int
    let targetOrbit: Int
    var angle: Double
    var rotationSpeed: Double
    
    init(id: UUID = UUID(), type: PlanetType, currentOrbit: Int, targetOrbit: Int, angle: Double = 0, rotationSpeed: Double = 1.0) {
        self.id = id
        self.type = type
        self.currentOrbit = currentOrbit
        self.targetOrbit = targetOrbit
        self.angle = angle
        self.rotationSpeed = rotationSpeed
    }
    
    var isCorrectlyPlaced: Bool {
        return currentOrbit == targetOrbit
    }
}


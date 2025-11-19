//
//  GameService.swift
//  cc91
//
//  Created on 2025-11-17.
//

import Foundation
import Combine

class GameService: ObservableObject {
    @Published var levels: [GameLevel] = []
    private let levelsKey = "saved_levels"
    
    init() {
        loadLevels()
    }
    
    func generatePuzzle(for level: Int) -> Puzzle {
        let difficulty = determineDifficulty(for: level)
        
        // Используем seed для одинаковой генерации при повторных попытках
        srand48(level * 12345)
        
        // Определяем паттерн уровня для разнообразия
        let pattern = determinePattern(for: level)
        
        let (numberOfOrbits, numberOfPlanets) = calculateComplexity(for: level, pattern: pattern)
        
        var planets: [Planet] = []
        let availableTypes = Array(PlanetType.allCases.prefix(min(numberOfPlanets, PlanetType.allCases.count)))
        
        switch pattern {
        case .simple:
            // Простой паттерн: каждая планета на соседней орбите
            planets = generateSimplePattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .reverse:
            // Обратный паттерн: планеты расположены в обратном порядке
            planets = generateReversePattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .swap:
            // Паттерн обмена: пары планет нужно поменять местами
            planets = generateSwapPattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .cluster:
            // Кластер: все планеты на внешних орбитах, нужно переместить на внутренние
            planets = generateClusterPattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .scatter:
            // Рассеяние: планеты случайно разбросаны
            planets = generateScatterPattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .cascade:
            // Каскад: планеты нужно переместить по цепочке
            planets = generateCascadePattern(types: availableTypes, orbits: numberOfOrbits)
            
        case .mirror:
            // Зеркало: планеты нужно зеркально отразить
            planets = generateMirrorPattern(types: availableTypes, orbits: numberOfOrbits)
        }
        
        // Добавляем время для более сложных уровней
        let timeLimit: TimeInterval? = {
            switch difficulty {
            case .expert:
                return Double(120 + (level - 30) * 5) // 2-4 минуты
            case .hard where level % 5 == 0:
                return 180.0 // 3 минуты на каждом 5-м уровне в Hard
            default:
                return nil
            }
        }()
        
        return Puzzle(
            levelNumber: level,
            planets: planets,
            numberOfOrbits: numberOfOrbits,
            timeLimit: timeLimit,
            difficulty: difficulty
        )
    }
    
    private enum PuzzlePattern {
        case simple      // Уровни 1-5: базовая механика
        case reverse     // Уровни 6-10: обратный порядок
        case swap        // Уровни 11-15: обмен парами
        case cluster     // Уровни 16-20: кластеризация
        case scatter     // Уровни 21-30: случайное размещение
        case cascade     // Уровни 31-40: цепная реакция
        case mirror      // Уровни 41-50: зеркальное отражение
    }
    
    private func determinePattern(for level: Int) -> PuzzlePattern {
        switch level {
        case 1...5: return .simple
        case 6...10: return .reverse
        case 11...15: return .swap
        case 16...20: return .cluster
        case 21...30: return .scatter
        case 31...40: return .cascade
        default: return .mirror
        }
    }
    
    private func calculateComplexity(for level: Int, pattern: PuzzlePattern) -> (orbits: Int, planets: Int) {
        let baseOrbits = 3
        let basePlanets = 2
        
        switch pattern {
        case .simple:
            return (min(baseOrbits + (level - 1) / 2, 4), min(basePlanets + (level - 1) / 2, 3))
        case .reverse:
            return (min(4 + (level - 6) / 2, 5), min(3 + (level - 6) / 2, 4))
        case .swap:
            return (5, min(4 + (level - 11) / 3, 5))
        case .cluster:
            return (6, min(4 + (level - 16) / 2, 6))
        case .scatter:
            return (min(6 + (level - 21) / 4, 7), min(5 + (level - 21) / 4, 6))
        case .cascade:
            return (7, 6)
        case .mirror:
            return (7, 6)
        }
    }
    
    // MARK: - Pattern Generators
    
    private func generateSimplePattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            let currentOrbit = max(1, (targetOrbit + 1) % (orbits + 1))
            
            planets.append(Planet(
                type: type,
                currentOrbit: currentOrbit == 0 ? 1 : currentOrbit,
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 0.8...1.2)
            ))
        }
        return planets
    }
    
    private func generateReversePattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            let currentOrbit = orbits - (index % orbits) // Обратный порядок
            
            planets.append(Planet(
                type: type,
                currentOrbit: currentOrbit,
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 0.6...1.4)
            ))
        }
        return planets
    }
    
    private func generateSwapPattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            // Меняем местами пары
            let currentOrbit: Int
            if index % 2 == 0 && index + 1 < types.count {
                currentOrbit = ((index + 1) % orbits) + 1
            } else {
                currentOrbit = ((index - 1) % orbits) + 1
            }
            
            planets.append(Planet(
                type: type,
                currentOrbit: max(1, currentOrbit),
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 0.7...1.3)
            ))
        }
        return planets
    }
    
    private func generateClusterPattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            // Все планеты начинают на внешних орбитах
            let currentOrbit = max(orbits - 1, 1)
            
            planets.append(Planet(
                type: type,
                currentOrbit: currentOrbit,
                targetOrbit: targetOrbit,
                angle: Double(index) * (2 * .pi / Double(types.count)),
                rotationSpeed: Double.random(in: 0.5...1.0)
            ))
        }
        return planets
    }
    
    private func generateScatterPattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        var usedOrbits: Set<Int> = []
        
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            
            // Случайная орбита, но не целевая и не занятая
            var currentOrbit: Int
            repeat {
                currentOrbit = Int.random(in: 1...orbits)
            } while currentOrbit == targetOrbit || (usedOrbits.contains(currentOrbit) && usedOrbits.count < orbits)
            
            usedOrbits.insert(currentOrbit)
            
            planets.append(Planet(
                type: type,
                currentOrbit: currentOrbit,
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 0.4...1.6)
            ))
        }
        return planets
    }
    
    private func generateCascadePattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            // Планеты по цепочке: каждая на месте следующей
            let currentOrbit = ((index + 1) % types.count) % orbits + 1
            
            planets.append(Planet(
                type: type,
                currentOrbit: currentOrbit,
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 0.9...1.5)
            ))
        }
        return planets
    }
    
    private func generateMirrorPattern(types: [PlanetType], orbits: Int) -> [Planet] {
        var planets: [Planet] = []
        let mid = orbits / 2 + 1
        
        for (index, type) in types.enumerated() {
            let targetOrbit = (index % orbits) + 1
            // Зеркальное отражение относительно средней орбиты
            let currentOrbit = mid + (mid - targetOrbit)
            let clampedOrbit = max(1, min(orbits, currentOrbit))
            
            planets.append(Planet(
                type: type,
                currentOrbit: clampedOrbit,
                targetOrbit: targetOrbit,
                angle: Double.random(in: 0...(2 * .pi)),
                rotationSpeed: Double.random(in: 1.0...1.8)
            ))
        }
        return planets
    }
    
    private func determineDifficulty(for level: Int) -> Puzzle.Difficulty {
        switch level {
        case 1...5: return .easy
        case 6...15: return .medium
        case 16...30: return .hard
        default: return .expert
        }
    }
    
    func completeLevel(_ levelNumber: Int, score: Int, stars: Int) {
        if let index = levels.firstIndex(where: { $0.levelNumber == levelNumber }) {
            levels[index].isCompleted = true
            levels[index].bestScore = max(levels[index].bestScore, score)
            levels[index].stars = max(levels[index].stars, stars)
            
            // Unlock next level
            if levelNumber < levels.count {
                let nextIndex = levels.firstIndex(where: { $0.levelNumber == levelNumber + 1 })
                if let nextIndex = nextIndex {
                    levels[nextIndex].isUnlocked = true
                }
            }
            
            saveLevels()
        }
    }
    
    func resetProgress() {
        initializeLevels()
        saveLevels()
    }
    
    private func initializeLevels() {
        levels = (1...50).map { levelNum in
            GameLevel(
                levelNumber: levelNum,
                isUnlocked: levelNum == 1,
                isCompleted: false,
                bestScore: 0,
                stars: 0
            )
        }
    }
    
    private func loadLevels() {
        if let data = UserDefaults.standard.data(forKey: levelsKey),
           let decoded = try? JSONDecoder().decode([GameLevel].self, from: data) {
            levels = decoded
        } else {
            initializeLevels()
        }
    }
    
    private func saveLevels() {
        if let encoded = try? JSONEncoder().encode(levels) {
            UserDefaults.standard.set(encoded, forKey: levelsKey)
        }
    }
}


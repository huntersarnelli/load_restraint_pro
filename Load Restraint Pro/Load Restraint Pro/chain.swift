//
//  chain.swift
//  Load Restraint Pro
//
//  Created by Hunter Sarnelli on 8/25/25.
//

import Foundation

struct Chain: Identifiable {
    let id = UUID()
    var name: String = "Chain 1"
    var strength: Double = 10000  // Default 10,000 lbs
    var totalLength: Double = 0
    var longitudinal: Double = 0
    var _vertical: Double = 0  // Input value; 0 means compute if possible
    var _lateral: Double = 0   // Input value; 0 means compute if possible
    var direction: String = "Forward"  // "Forward" or "Aft"
    
    // Computed vertical (use input or calculate if missing)
    var vertical: Double {
        if _vertical > 0 { return _vertical }
        if canComputeMissing {
            return sqrt(totalLength * totalLength - longitudinal * longitudinal - _lateral * _lateral)
        }
        return 0
    }
    
    // Computed lateral (use input or calculate if missing)
    var lateral: Double {
        if _lateral > 0 { return _lateral }
        if canComputeMissing {
            return sqrt(totalLength * totalLength - longitudinal * longitudinal - _vertical * _vertical)
        }
        return 0
    }
    
    // Helper: Can we compute a missing component?
    private var canComputeMissing: Bool {
        totalLength > 0 && longitudinal >= 0 &&
        ((_vertical > 0 && _lateral == 0) || (_vertical == 0 && _lateral > 0)) &&
        (totalLength * totalLength > longitudinal * longitudinal + (_vertical > 0 ? _vertical * _vertical : _lateral * _lateral))
    }
    
    // Validation warning if both components provided but inconsistent
    var warning: String {
        if _vertical > 0 && _lateral > 0 && totalLength > 0 {
            let expectedL = sqrt(longitudinal * longitudinal + _vertical * _vertical + _lateral * _lateral)
            if abs(expectedL - totalLength) > 0.01 {  // Small tolerance for measurement error
                return "Warning: Measurements inconsistent. Expected total length ≈ \(String(format: "%.2f", expectedL)) based on components."
            }
        }
        if totalLength > 0 && longitudinal > totalLength {
            return "Warning: Longitudinal cannot exceed total length."
        }
        return ""
    }
    
    // Computed restraints
    var fwdRestraint: Double {
        if totalLength > 0 && direction == "Forward" {
            return (longitudinal / totalLength) * strength
        }
        return 0
    }
    var aftRestraint: Double {
        if totalLength > 0 && direction == "Aft" {
            return (longitudinal / totalLength) * strength
        }
        return 0
    }
    var vertRestraint: Double { totalLength > 0 ? (vertical / totalLength) * strength : 0 }
    var latRestraint: Double { totalLength > 0 ? (lateral / totalLength) * strength : 0 }
}

//
//  CuerpoCeleste.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este archivo define el "Molde" de los datos que recibimos del espacio.

// La IA generó la estructura base del protocolo `Codable` para mapear JSON a Swift.
// La IA agrupó las claves de decodificación en el enum `CodingKeys`.

// Definí las propiedades críticas (gravedad, densidad) para calcular la viabilidad de aterrizaje.
// Implementé el sistema de "Datos Manuales" para corregir imprecisiones de la API en tiempo real.
// Diseñé la lógica de negocio para la recomendación de equipo y el cálculo de supervivencia.
// Formatee los datos científicos brutos en texto legible para la interfaz visual.

import SwiftUI

struct RespuestaSistemaSolar: Codable {
    let bodies: [CuerpoCeleste]
}

struct CuerpoCeleste: Codable, Identifiable {
    let id: String
    let nombreIngles: String
    let esPlaneta: Bool
    let gravedad: Double?
    let densidad: Double?
    let temperaturaMedia: Int?
    let semimajorAxis: Double?
    
    enum CodingKeys: String, CodingKey {
        case id
        case nombreIngles = "englishName"
        case esPlaneta = "isPlanet"
        case gravedad = "gravity"
        case densidad = "density"
        case temperaturaMedia = "meanTemp"
        case semimajorAxis = "semimajorAxis"
    }
    
    // --- DATOS MANUALES (Corrección de Errores de API) ---
    var datosManuales: (temp: Int, esGas: Bool, grav: Double?)? {
        switch nombreIngles.lowercased() {
        case "sun": return (5778, true, 274.0)
        case "mercury": return (440, false, 3.7)
        case "venus": return (737, false, 8.87)
        case "earth": return (288, false, 9.8)
        case "mars": return (210, false, 3.71)
        case "jupiter": return (165, true, 24.79)
        case "saturn": return (134, true, 10.44)
        case "uranus": return (76, true, 8.69)
        case "neptune": return (72, true, 11.15)
        case "pluto": return (44, false, 0.62)
        case "moon": return (250, false, 1.62)
        default: return nil
        }
    }
    
    //Gravedad (Prioridad Manual -> API -> 0)
    var gravedadReal: Double {
        if let manual = datosManuales, let g = manual.grav { return g }
        return gravedad ?? 0.0
    }
    
    var textoGravedad: String {
        return gravedadReal > 0 ? String(format: "%.2f", gravedadReal) : "Desc."
    }
    
    //Temperatura
    var tempCelsius: Int {
        if let manual = datosManuales { return manual.temp - 273 }
        guard let t = temperaturaMedia else { return -9999 }
        return t - 273
    }
    
    var textoTemperatura: String {
        if tempCelsius == -9999 { return "Desc." }
        return "\(tempCelsius)°C"
    }
    
    //Distancia Inteligente (Arreglo Luna)
    var distanciaTexto: String {
        guard let km = semimajorAxis, km > 0 else { return "Desc." }
        
        if km < 1_000_000 {
            // Si es menos de un millón (ej. Luna), mostramos km exactos
            return String(format: "%.0f km", km)
        } else {
            // Si es lejos, mostramos Millones
            let millonesKm = km / 1_000_000
            return String(format: "%.1f M km", millonesKm)
        }
    }
    
    //Semáforo
    var colorEstado: Color {
        if nombreIngles.lowercased() == "sun" { return .red }
        if esGaseoso { return .red }
        if tempCelsius > 60 || tempCelsius < -60 { return .orange }
        return .green
    }
    
    var esGaseoso: Bool {
        if let manual = datosManuales { return manual.esGas }
        if let d = densidad, d < 2.0 { return true }
        return false
    }
    
    //Imagen
    var imagenURL: String {
        switch nombreIngles.lowercased() {
        case "sun": return "https://upload.wikimedia.org/wikipedia/commons/c/c3/Solar_sys8.jpg"
        case "mercury": return "https://upload.wikimedia.org/wikipedia/commons/thumb/4/4a/Mercury_in_true_color.jpg/600px-Mercury_in_true_color.jpg"
        case "venus": return "https://upload.wikimedia.org/wikipedia/commons/e/e5/Venus-real_color.jpg"
        case "earth": return "https://upload.wikimedia.org/wikipedia/commons/thumb/9/97/The_Earth_seen_from_Apollo_17.jpg/600px-The_Earth_seen_from_Apollo_17.jpg"
        case "mars": return "https://upload.wikimedia.org/wikipedia/commons/thumb/0/02/OSIRIS_Mars_true_color.jpg/600px-OSIRIS_Mars_true_color.jpg"
        case "jupiter": return "https://upload.wikimedia.org/wikipedia/commons/thumb/2/2b/Jupiter_and_its_shrunken_Great_Red_Spot.jpg/600px-Jupiter_and_its_shrunken_Great_Red_Spot.jpg"
        case "saturn": return "https://upload.wikimedia.org/wikipedia/commons/thumb/c/c7/Saturn_during_Equinox.jpg/600px-Saturn_during_Equinox.jpg"
        case "uranus": return "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3d/Uranus2.jpg/600px-Uranus2.jpg"
        case "neptune": return "https://upload.wikimedia.org/wikipedia/commons/thumb/6/63/Neptune_-_Voyager_2_%2829347980845%29_flatten_crop.jpg/600px-Neptune_-_Voyager_2_%2829347980845%29_flatten_crop.jpg"
        case "moon": return "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/FullMoon2010.jpg/600px-FullMoon2010.jpg"
        case "pluto": return "https://upload.wikimedia.org/wikipedia/commons/thumb/e/ef/Pluto_in_True_Color_-_High-Res.jpg/600px-Pluto_in_True_Color_-_High-Res.jpg"
        case "io": return "https://upload.wikimedia.org/wikipedia/commons/7/7b/Io_highest_resolution_true_color.jpg"
        case "europa": return "https://upload.wikimedia.org/wikipedia/commons/5/54/Europa-moon.jpg"
        case "titan": return "https://upload.wikimedia.org/wikipedia/commons/4/45/Titan_in_natural_color_Cassini.jpg"
        default: return ""
        }
    }
    
    var recomendacionEquipo: String {
        // CASO SOL
        if nombreIngles.lowercased() == "sun" { return "⚠️ ESTRELLA - NO ACERCARSE" }
        
        if esGaseoso { return "⛔ Solo Vuelo Orbital (Gas)" }
        
        let t = tempCelsius
        if t != -9999 && t > 400 { return "💀 Calor Extremo (No Viable)" }
        
        var equipo = [String]()
        if t != -9999 && t < -20 { equipo.append("❄️ Traje Térmico") }
        if t != -9999 && t > 40 { equipo.append("🛡️ Escudo Calor") }
        if gravedadReal < 3.0 && gravedadReal > 0 { equipo.append("🥾 Botas Mag.") }
        
        return equipo.isEmpty ? "✅ Equipo Estándar" : equipo.joined(separator: " + ")
    }
    
    var porcentajeSupervivencia: Int {
        if nombreIngles.lowercased() == "sun" { return 0 }
        var score = 100
        let t = tempCelsius
        
        if t != -9999 && (t > 60 || t < -50) { score -= 50 }
        if t != -9999 && (t > 150 || t < -150) { score = 0 }
        if gravedadReal > 15 { score = 0 }
        if esGaseoso { score = 0 }
        
        return max(0, score)
    }
}

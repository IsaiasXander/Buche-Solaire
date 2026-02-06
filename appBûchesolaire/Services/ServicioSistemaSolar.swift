//
//  ServicioSistemaSolar.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este archivo actúa como la capa de red ("Antena") que se comunica con la API externa.

// La IA proveyó la sintaxis estándar de `URLSession` y `async/await` para realizar peticiones asíncronas.

// Implementé el sistema de autenticación segura inyectando el `Bearer Token` en los encabezados HTTP.
// Desarrollé el algoritmo de filtrado (`filter`) para eliminar objetos sin datos físicos (gravedad/densidad) y optimizar la lista.
// Diseñé la lógica de ordenamiento para presentar los cuerpos celestes organizados por su gravedad descendente.

import Foundation

class ServicioSistemaSolar {
    
    func obtenerCuerpos() async throws -> [CuerpoCeleste] {
        
        let urlString = "https://api.le-systeme-solaire.net/rest/bodies/"
        guard let url = URL(string: urlString) else { return [] }
        
        var request = URLRequest(url: url)
        
        let miLlave = "AQUI_INSETAR_KEY_DE_LA_API"
        
        request.setValue("Bearer \(miLlave)", forHTTPHeaderField: "Authorization")
        
        print("🔭 Iniciando escaneo del Sistema Solar...")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            print("📡 Estado de la Red: \(httpResponse.statusCode)")
            if httpResponse.statusCode == 401 {
                print("⚠️ Error 401: Llave rechazada. Verifica credenciales.")
            }
        }
        
        let respuesta = try JSONDecoder().decode(RespuestaSistemaSolar.self, from: data)
        
        let cuerposUtiles = respuesta.bodies.filter { body in
            return body.gravedad != nil && body.densidad != nil
        }
        
        // Ordenamos por gravedad descendente (Los gigantes primero)
        return cuerposUtiles.sorted { ($0.gravedad ?? 0) > ($1.gravedad ?? 0) }
    }
}

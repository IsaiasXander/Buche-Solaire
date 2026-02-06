//
//  SistemaSolarViewModel.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este es el "Cerebro" de la lógica de negocio y gestión de estado.

// La IA estructuró la clase `ObservableObject` y las propiedades `@Published` para la reactividad de la interfaz.

// Implementé el sistema de persistencia híbrida que sincroniza SQLite (Local) y Firebase (Nube) simultáneamente.
// Diseñé el protocolo de "Restauración Automática" para recuperar datos de la nube si la base de datos local está vacía.
// Controlé la concurrencia y seguridad de hilos usando `@MainActor` y `Task` para evitar condiciones de carrera en la UI.

import Foundation

@MainActor
class SistemaSolarViewModel: ObservableObject {
    
    private var todosLosCuerpos: [CuerpoCeleste] = []
    var indiceActual = 20
    
    @Published var cuerposFiltrados: [CuerpoCeleste] = []
    @Published var misionesGuardadas: [MisionLocal] = []
    @Published var cargando: Bool = false
    @Published var mensajeError: String? = nil
    
    var totalCuerpos: Int { todosLosCuerpos.count }
    
    private let servicio = ServicioSistemaSolar()
    
    func escanearSistema() {
        self.cargando = true
        Task {
            do {
                let datos = try await servicio.obtenerCuerpos()
                
                self.todosLosCuerpos = datos.sorted {
                    if !$0.imagenURL.isEmpty && $1.imagenURL.isEmpty { return true }
                    if $0.imagenURL.isEmpty && !$1.imagenURL.isEmpty { return false }
                    return ($0.gravedad ?? 0) > ($1.gravedad ?? 0)
                }
                
                self.cuerposFiltrados = Array(self.todosLosCuerpos.prefix(20))
                self.indiceActual = 20
                self.cargando = false
                
            } catch {
                self.mensajeError = error.localizedDescription
                self.cargando = false
            }
        }
    }
    
    func cargarMas() {
        guard indiceActual < todosLosCuerpos.count else { return }
        let fin = min(indiceActual + 20, todosLosCuerpos.count)
        let nuevos = todosLosCuerpos[indiceActual..<fin]
        cuerposFiltrados.append(contentsOf: nuevos)
        indiceActual = fin
    }
    
    func filtrar(texto: String) {
        if texto.isEmpty {
            cuerposFiltrados = Array(todosLosCuerpos.prefix(indiceActual))
        } else {
            cuerposFiltrados = todosLosCuerpos.filter { $0.nombreIngles.lowercased().contains(texto.lowercased()) }
        }
    }
    
    // --- SQLITE + FIREBASE SINCRONIZADOS ---
    
    // 1. GUARDAR
    func guardarEnBitacora(nombre: String, nota: String) {
        GestorSQLite.compartido.guardarMision(nombre: nombre, nota: nota) // iPhone
        GestorFirebase.compartido.guardarMision(nombre: nombre, nota: nota) // Nube
        leerBitacora()
    }
    
    // 2. LEER (Híbrido: Local + Nube)
    func leerBitacora() {
        // 1. Primero intentamos leer lo local
        let locales = GestorSQLite.compartido.obtenerMisiones()
        
        if !locales.isEmpty {
            // Si hay datos en el cel, los usamos
            self.misionesGuardadas = locales
        } else {
            // 2. Si SQLite está vacío (App reinstalada), buscamos en Firebase
            print("💾 SQLite vacío. Iniciando protocolo de recuperación...")
            
            GestorFirebase.compartido.recuperarMisiones { [weak self] remotas in
                // Corrección de seguridad de hilos para @MainActor
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    
                    // Actualizamos la vista
                    self.misionesGuardadas = remotas
                    
                    // IMPORTANTE: Volvemos a guardar en SQLite para que la próxima vez sea rápido
                    for m in remotas {
                        GestorSQLite.compartido.guardarMision(nombre: m.nombreCuerpo, nota: m.nota)
                    }
                }
            }
        }
    }
    
    // 3. TOGGLE COMPLETADA
    func toggleMision(mision: MisionLocal) {
        // iPhone
        GestorSQLite.compartido.actualizarEstado(id: mision.id, completada: !mision.completada)
        // Nube (Usamos el nombre para encontrarla)
        GestorFirebase.compartido.actualizarEstado(nombre: mision.nombreCuerpo, completada: !mision.completada)
        
        leerBitacora()
    }
    
    // 4. BORRAR
    func borrarVisual(indexSet: IndexSet) {
        for index in indexSet {
            let mision = misionesGuardadas[index]
            // iPhone
            GestorSQLite.compartido.borrarMision(id: mision.id)
            // Nube
            GestorFirebase.compartido.borrarMision(nombre: mision.nombreCuerpo)
        }
        leerBitacora()
    }
    
    // Auxiliar para borrar desde botón individual si se requiere
    func borrarMision(mision: MisionLocal) {
        GestorSQLite.compartido.borrarMision(id: mision.id)
        GestorFirebase.compartido.borrarMision(nombre: mision.nombreCuerpo)
        leerBitacora()
    }
    
    func obtenerCuerpoPorNombre(_ nombre: String) -> CuerpoCeleste? {
        return todosLosCuerpos.first { $0.nombreIngles == nombre }
    }
}

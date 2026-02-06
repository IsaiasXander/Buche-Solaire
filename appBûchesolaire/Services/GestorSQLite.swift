//
//  GestorSQLite.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este archivo maneja la persistencia de datos local (Offline) usando SQLite.

// La IA proveyó el código base ("boilerplate") para interactuar con la API de C de SQLite3 (punteros opacos, sentencias preparadas).

// Diseñé el esquema de la tabla "Misiones", agregando la columna lógica `Completada` para el seguimiento de tareas.
// Implementé el sistema de versionado de base de datos (V3) para forzar la actualización de la estructura de tablas.
// Desarrollé las funciones CRUD específicas (Guardar, Actualizar Estado, Borrar) adaptadas a la lógica de negocio de la app.

import Foundation
import SQLite3

struct MisionLocal: Identifiable {
    let id: Int
    let nombreCuerpo: String
    let nota: String
    let fecha: String
    let completada: Bool
}

class GestorSQLite {
    static let compartido = GestorSQLite()
    var db: OpaquePointer?
    
    init() {
        abrirBaseDatos()
        crearTabla()
    }
    
    func abrirBaseDatos() {
        let fileUrl = try! FileManager.default
            .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            .appendingPathComponent("VeldinLogV3.sqlite") // CAMBIADO PARA RESETEAR TABLA
        
        if sqlite3_open(fileUrl.path, &db) != SQLITE_OK { print("❌ Error DB") }
    }
    
    func crearTabla() {
        // Agregamos columna COMPLETADA (INTEGER 0 o 1)
        let sql = "CREATE TABLE IF NOT EXISTS Misiones(Id INTEGER PRIMARY KEY AUTOINCREMENT, Nombre TEXT, Nota TEXT, Fecha TEXT, Completada INTEGER);"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK { sqlite3_step(stmt) }
        sqlite3_finalize(stmt)
    }
    
    func guardarMision(nombre: String, nota: String) {
        let sql = "INSERT INTO Misiones (Nombre, Nota, Fecha, Completada) VALUES (?, ?, ?, 0);"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (nombre as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (nota as NSString).utf8String, -1, nil)
            let fecha = ISO8601DateFormatter().string(from: Date())
            sqlite3_bind_text(stmt, 3, (fecha as NSString).utf8String, -1, nil)
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
    
    // Función para marcar como completada
    func actualizarEstado(id: Int, completada: Bool) {
        let sql = "UPDATE Misiones SET Completada = ? WHERE Id = ?;"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, completada ? 1 : 0)
            sqlite3_bind_int(stmt, 2, Int32(id))
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
    
    func obtenerMisiones() -> [MisionLocal] {
        let sql = "SELECT * FROM Misiones ORDER BY Id DESC;"
        var stmt: OpaquePointer?
        var lista: [MisionLocal] = []
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_int(stmt, 0)
                let nombre = String(cString: sqlite3_column_text(stmt, 1))
                let nota = String(cString: sqlite3_column_text(stmt, 2))
                let fecha = String(cString: sqlite3_column_text(stmt, 3))
                let comp = sqlite3_column_int(stmt, 4) == 1
                
                lista.append(MisionLocal(id: Int(id), nombreCuerpo: nombre, nota: nota, fecha: fecha, completada: comp))
            }
        }
        sqlite3_finalize(stmt)
        return lista
    }
    
    func borrarMision(id: Int) {
        let sql = "DELETE FROM Misiones WHERE Id = ?;"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(id))
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)
    }
}

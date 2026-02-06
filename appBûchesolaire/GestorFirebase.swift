//
//  GestorFirebase.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este archivo gestiona la persistencia en la nube (Online) utilizando Firebase Firestore.

// La IA proveyó la configuración inicial de `FirebaseFirestore` y la sintaxis básica para leer/escribir documentos.

// Implementé funciones CRUD personalizadas (Guardar, Actualizar, Borrar) que buscan documentos por nombre para mantener la sincronización lógica con la base de datos local.
// Diseñé el sistema de "Recuperación de Respaldo" (`recuperarMisiones`) para restaurar automáticamente el historial de misiones si se reinstala la aplicación.
// Gestioné manualmente el mapeo de datos (JSON a Objeto) para asegurar que la app no falle si faltan campos en la nube.

import Foundation
import FirebaseFirestore

class GestorFirebase {
    
    static let compartido = GestorFirebase()
    let db = Firestore.firestore()
    
    //GUARDAR
    func guardarMision(nombre: String, nota: String) {
        db.collection("Misiones").addDocument(data: [
            "nombre": nombre,
            "nota": nota,
            "fecha": ISO8601DateFormatter().string(from: Date()),
            "completada": false,
            "creadoPor": "Ratchet"
        ])
    }
    
    //ACTUALIZAR ESTADO
    func actualizarEstado(nombre: String, completada: Bool) {
        // Buscamos la misión por su nombre en la nube
        db.collection("Misiones").whereField("nombre", isEqualTo: nombre).getDocuments { snapshot, error in
            // Si la encuentra, actualiza TODOS los documentos con ese nombre
            if let documentos = snapshot?.documents {
                for doc in documentos {
                    doc.reference.updateData(["completada": completada])
                    print("☁️ Firebase actualizado: \(nombre) -> \(completada ? "Completada" : "Pendiente")")
                }
            }
        }
    }
    
    //BORRAR MISIÓN
    func borrarMision(nombre: String) {
        db.collection("Misiones").whereField("nombre", isEqualTo: nombre).getDocuments { snapshot, error in
            if let documentos = snapshot?.documents {
                for doc in documentos {
                    doc.reference.delete()
                    print("☁️ Firebase eliminado: \(nombre)")
                }
            }
        }
    }


    //RECUPERAR TODO
    func recuperarMisiones(completion: @escaping ([MisionLocal]) -> Void) {
        db.collection("Misiones").getDocuments { snapshot, error in
            var listaRecuperada: [MisionLocal] = []
            
            if let documentos = snapshot?.documents {
                for doc in documentos {
                    let data = doc.data()
                    let nombre = data["nombre"] as? String ?? "Desconocido"
                    let nota = data["nota"] as? String ?? ""
                    let fecha = data["fecha"] as? String ?? ""
                    let completada = data["completada"] as? Bool ?? false
                    
                    // Creamos un objeto temporal. El ID será aleatorio porque SQLite lo generará nuevo al guardar.
                    let mision = MisionLocal(id: Int.random(in: 0...99999), nombreCuerpo: nombre, nota: nota, fecha: fecha, completada: completada)
                    listaRecuperada.append(mision)
                }
            }
            print("☁️ Se recuperaron \(listaRecuperada.count) misiones de la nube")
            completion(listaRecuperada)
        }
    }
}

//
//  appBu_chesolaireApp.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Este es el punto de entrada de la aplicación (El "Ignition" del cohete).

// La IA proveyó la estructura del ciclo de vida SwiftUI (`App`) y el adaptador `UIApplicationDelegateAdaptor`.

// Integré la librería `FirebaseCore` para inicializar los servicios en la nube al arranque.
// Configuré el `AppDelegate` para asegurar que la conexión a Google esté lista antes de cargar la interfaz visual.
// Implementé logs de depuración ("🔥") para verificar la conexión exitosa en la consola.

import SwiftUI
import FirebaseCore

//Creador del Enlace
// Esta clase sirve para "configurar" Firebase justo cuando la app nace.
class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    print("🔥 Firebase Configurado con Éxito")
    return true
  }
}

@main
struct appBu_chesolaireApp: App {
    //Conectamos el AppDelegate a la App visual
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

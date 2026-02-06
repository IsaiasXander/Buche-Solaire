//
//  ContentView.swift
//  appBûchesolaire
//
//  Created by Isaias Xander on 13/12/25.
//

// NOTAS:
// Controlador principal de la interfaz gráfica (UI).

// La IA proveyó los componentes básicos de SwiftUI como `List` y `VStack`.
// La IA sugirió el uso de `LazyVGrid` para optimizar el rendimiento del scroll en la lista de planetas.

// Implementé la navegación principal mediante `TabView` para separar las secciones "Radar" y "Bitácora".
// Diseñe la identidad visual usando iconos SF Symbols dinámicos (Mundo vs Luna) según el tipo de cuerpo celeste.
// Conecté la vista con `SistemaSolarViewModel` para manejar el estado de carga y sincronizar datos en tiempo real.
// Formatee los datos científicos (Gravedad m/s², Temperatura) para facilitar su lectura rápida en las tarjetas.

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = SistemaSolarViewModel()
    @State private var textoBusqueda = ""
    
    let columnas = [GridItem(.adaptive(minimum: 150))]
    
    var fondoEspacial: some View {
        LinearGradient(gradient: Gradient(colors: [Color(red: 0.05, green: 0.05, blue: 0.2), Color.black]), startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
    }
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
        UITableView.appearance().backgroundColor = .clear
    }
    
    var body: some View {
        TabView {
            // PESTAÑA 1: EXPLORAR
            NavigationView {
                ZStack {
                    fondoEspacial
                    VStack {
                        TextField("🔍 Buscar cuerpo...", text: $textoBusqueda)
                            .padding(12)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(10)
                            .padding(.horizontal)
                            .foregroundColor(.white)
                            .onChange(of: textoBusqueda) { nuevo in viewModel.filtrar(texto: nuevo) }
                        
                        if viewModel.cargando {
                            ProgressView("Escaneando...").colorScheme(.dark).padding(.top, 50)
                        } else {
                            ScrollView {
                                LazyVGrid(columns: columnas, spacing: 20) {
                                    ForEach(viewModel.cuerposFiltrados) { cuerpo in
                                        NavigationLink(destination: DetalleVisualView(cuerpo: cuerpo, viewModel: viewModel)) {
                                            TarjetaPlaneta(cuerpo: cuerpo)
                                        }
                                    }
                                }
                                .padding()
                                
                                // BOTÓN CARGAR MÁS
                                if textoBusqueda.isEmpty && viewModel.cuerposFiltrados.count < viewModel.totalCuerpos {
                                    Button(action: { viewModel.cargarMas() }) {
                                        Text("⬇️ Cargar siguientes 20...")
                                            .foregroundColor(.cyan)
                                            .padding()
                                    }
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Bûche Solaire 🛰️")
            }
            .tabItem { Label("Radar", systemImage: "dot.radiowaves.left.and.right") }
            
            // PESTAÑA 2: BITÁCORA
            NavigationView {
                ZStack {
                    fondoEspacial
                    if viewModel.misionesGuardadas.isEmpty {
                        VStack {
                            Image(systemName: "moon.fill").font(.system(size: 50)).foregroundColor(.gray)
                            Text("Sin misiones activas").foregroundColor(.gray).padding()
                        }
                    } else {
                        List {
                            ForEach(viewModel.misionesGuardadas) { mision in
                                NavigationLink(destination: resolverDestino(nombre: mision.nombreCuerpo)) {
                                    FilaMision(mision: mision, viewModel: viewModel)
                                }
                                .listRowBackground(Color.white.opacity(0.1))
                            }
                            .onDelete { indices in
                                viewModel.borrarVisual(indexSet: indices)
                            }
                        }
                        .listStyle(.plain)
                    }
                }
                .navigationTitle("Bitácora 💾")
                .onAppear { viewModel.leerBitacora() }
            }
            .tabItem { Label("Misiones", systemImage: "checklist") }
        }
        .onAppear { viewModel.escanearSistema() }
        .accentColor(.cyan)
    }
    
    func resolverDestino(nombre: String) -> some View {
        if let cuerpo = viewModel.obtenerCuerpoPorNombre(nombre) {
            return AnyView(DetalleVisualView(cuerpo: cuerpo, viewModel: viewModel))
        } else {
            return AnyView(Text("Datos de '\(nombre)' no disponibles en radar").foregroundColor(.white))
        }
    }
}

// RESTO DE SUBVISTAS (Tarjeta, Fila, Detalle...)

struct TarjetaPlaneta: View {
    let cuerpo: CuerpoCeleste
    
    var body: some View {
        VStack {
            if !cuerpo.imagenURL.isEmpty {
                AsyncImage(url: URL(string: cuerpo.imagenURL)) { image in
                    image.resizable().aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView().frame(height: 100)
                }
                .frame(width: 110, height: 110)
            } else {
                Image(systemName: "circle.dashed.inset.filled")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                    .frame(height: 110)
                    .padding(.top, 10)
            }
            
            Text(cuerpo.nombreIngles)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
            
            Text(cuerpo.esGaseoso ? "Gigante Gas" : (cuerpo.esPlaneta ? "Planeta" : "Asteroide"))
                .font(.caption)
                .foregroundColor(.gray)
            
            Capsule()
                .fill(cuerpo.colorEstado)
                .frame(height: 4)
                .padding(.horizontal, 30)
                .padding(.bottom, 10)
        }
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(cuerpo.colorEstado.opacity(0.5), lineWidth: 1)
        )
    }
}

struct FilaMision: View {
    let mision: MisionLocal
    @ObservedObject var viewModel: SistemaSolarViewModel
    
    var body: some View {
        HStack {
            // Usamos TapGesture para que el checkbox no active la navegación
            Image(systemName: mision.completada ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundColor(mision.completada ? .green : .gray)
                .onTapGesture {
                    viewModel.toggleMision(mision: mision)
                }
            
            VStack(alignment: .leading) {
                Text(mision.nombreCuerpo)
                    .font(.headline)
                    .strikethrough(mision.completada)
                    .foregroundColor(.white)
                
                Text(mision.nota)
                    .font(.caption)
                    .foregroundColor(.cyan)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 5)
    }
}

struct DetalleVisualView: View {
    let cuerpo: CuerpoCeleste
    @ObservedObject var viewModel: SistemaSolarViewModel
    @State private var notaUsuario = ""
    @Environment(\.presentationMode) var presentation
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    if !cuerpo.imagenURL.isEmpty {
                        AsyncImage(url: URL(string: cuerpo.imagenURL)) { img in
                            img.resizable().aspectRatio(contentMode: .fit)
                        } placeholder: { Color.clear }
                        .frame(height: 250)
                    } else {
                        Image(systemName: "circle.dashed.inset.filled")
                            .font(.system(size: 100))
                            .foregroundColor(.gray)
                            .padding(.top, 50)
                    }
                    
                    Text(cuerpo.nombreIngles).font(.system(size: 40, weight: .heavy)).foregroundColor(.white)
                    
                    LazyVGrid(columns: [GridItem(), GridItem(), GridItem()]) {
                        DatoCaja(titulo: "Temp", valor: cuerpo.textoTemperatura)
                        DatoCaja(titulo: "Gravedad", valor: cuerpo.textoGravedad)
                        DatoCaja(titulo: "Distancia", valor: cuerpo.distanciaTexto)
                    }
                    .padding()
                    
                    VStack(alignment: .leading) {
                        Text("REPORTE TÁCTICO").font(.caption).bold().foregroundColor(.gray)
                        HStack {
                            Text(cuerpo.recomendacionEquipo).font(.headline).foregroundColor(.white)
                            Spacer()
                            Image(systemName: cuerpo.esGaseoso ? "xmark.octagon.fill" : "checkmark.shield.fill")
                                .foregroundColor(cuerpo.colorEstado)
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading) {
                        Text("BITÁCORA DE CAPITÁN").font(.caption).bold().foregroundColor(.gray)
                        TextField("Notas de misión...", text: $notaUsuario)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(10)
                            .foregroundColor(.black)
                        
                        Button(action: {
                            viewModel.guardarEnBitacora(nombre: cuerpo.nombreIngles, nota: notaUsuario)
                            presentation.wrappedValue.dismiss()
                        }) {
                            Text("INICIAR MISIÓN")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.top)
                    }
                    .padding()
                }
            }
        }
    }
}

struct DatoCaja: View {
    let titulo: String
    let valor: String
    var body: some View {
        VStack {
            Text(valor).font(.title3).bold().foregroundColor(.white).minimumScaleFactor(0.5)
            Text(titulo).font(.caption).foregroundColor(.gray)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(10)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

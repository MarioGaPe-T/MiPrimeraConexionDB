import SwiftUI

struct ContentView: View {
    
    // base de datos
    let db = DatabaseManager()
    
    @State private var nombre = ""
    @State private var lista: [Persona] = []
    @State private var idSeleccionado: Int? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Mi primera conexión BD!")
                .font(.title)
                .bold()
                .padding(.top)
            
            TextField("Nombre", text: $nombre)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            HStack {
                
                Button(idSeleccionado == nil ? "Guardar" : "Actualizar") {
                    
                    if let id = idSeleccionado {
                        db.update(id: id, nuevoNombre: nombre)
                        idSeleccionado = nil
                    } else {
                        db.insert(nombre: nombre)
                    }
                    
                    nombre = ""
                    cargarDatos()
                }
                .padding()
                .background(idSeleccionado == nil ? Color.blue : Color.orange)
                .foregroundColor(.white)
                .cornerRadius(10)
                
                if idSeleccionado != nil {
                    Button("Cancelar") {
                        nombre = ""
                        idSeleccionado = nil
                    }
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
            
            List {
                ForEach(lista) { item in
                    HStack {
                        Text(item.nombre)
                        
                        Spacer()
                        
                        Button("Editar") {
                            nombre = item.nombre
                            idSeleccionado = item.id
                        }
                        .foregroundColor(.orange)
                        .buttonStyle(.borderless)
                        
                        Button("Eliminar") {
                            db.delete(id: item.id)
                            cargarDatos()
                            
                            if idSeleccionado == item.id {
                                nombre = ""
                                idSeleccionado = nil
                            }
                        }
                        .foregroundColor(.red)
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
        .onAppear {
            db.openDatabase()
            db.createTable()
            cargarDatos()
        }
    }
    
    func cargarDatos() {
        lista = db.fetch()
    }
}

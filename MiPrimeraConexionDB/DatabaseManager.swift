import Foundation
import SQLite3

struct Persona: Identifiable, Hashable {
    let id: Int
    let nombre: String
}

class DatabaseManager {
    
    static let shared = DatabaseManager()
    
    private var db: OpaquePointer?
    private let dbName = "MiPrimeraConexionDB.sqlite"
    
    private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
    
    func openDatabase() {
        if db != nil {
            return
        }
        
        do {
            let fileURL = try FileManager.default
                .url(
                    for: .documentDirectory,
                    in: .userDomainMask,
                    appropriateFor: nil,
                    create: false
                )
                .appendingPathComponent(dbName)
            
            if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
                print("Error al abrir la base de datos")
            } else {
                print("Base de datos abierta correctamente")
                print(fileURL.path)
            }
        } catch {
            print("Error obteniendo ruta de la base de datos: \(error)")
        }
    }
    
    func createTable() {
        let query = """
        CREATE TABLE IF NOT EXISTS personas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL
        );
        """
        
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Tabla creada correctamente")
            } else {
                print("Error al crear la tabla")
            }
        } else {
            print("Error preparando CREATE TABLE")
        }
        
        sqlite3_finalize(statement)
    }
    
    func insert(nombre: String) {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if nombreLimpio.isEmpty {
            return
        }
        
        let query = "INSERT INTO personas (nombre) VALUES (?);"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            
            sqlite3_bind_text(
                statement,
                1,
                (nombreLimpio as NSString).utf8String,
                -1,
                SQLITE_TRANSIENT
            )
            
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Registro guardado correctamente")
            } else {
                print("Error al guardar registro")
            }
            
        } else {
            print("Error preparando INSERT")
        }
        
        sqlite3_finalize(statement)
    }
    
    func fetch() -> [Persona] {
        var lista: [Persona] = []
        let query = "SELECT id, nombre FROM personas ORDER BY id DESC;"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(statement, 0))
                
                if let nombreC = sqlite3_column_text(statement, 1) {
                    let nombre = String(cString: nombreC)
                    lista.append(Persona(id: id, nombre: nombre))
                }
            }
            
        } else {
            print("Error preparando SELECT")
        }
        
        sqlite3_finalize(statement)
        return lista
    }
    
    func update(id: Int, nuevoNombre: String) {
        let nombreLimpio = nuevoNombre.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if nombreLimpio.isEmpty {
            return
        }
        
        let query = "UPDATE personas SET nombre = ? WHERE id = ?;"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            
            sqlite3_bind_text(
                statement,
                1,
                (nombreLimpio as NSString).utf8String,
                -1,
                SQLITE_TRANSIENT
            )
            
            sqlite3_bind_int(statement, 2, Int32(id))
            
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Registro actualizado correctamente")
            } else {
                print("Error al actualizar registro")
            }
            
        } else {
            print("Error preparando UPDATE")
        }
        
        sqlite3_finalize(statement)
    }
    
    func delete(id: Int) {
        let query = "DELETE FROM personas WHERE id = ?;"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            
            sqlite3_bind_int(statement, 1, Int32(id))
            
            if sqlite3_step(statement) == SQLITE_DONE {
                print("Registro eliminado correctamente")
            } else {
                print("Error al eliminar registro")
            }
            
        } else {
            print("Error preparando DELETE")
        }
        
        sqlite3_finalize(statement)
    }
    
    deinit {
        sqlite3_close(db)
    }
}

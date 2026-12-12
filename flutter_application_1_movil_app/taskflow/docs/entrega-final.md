# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/BryanSLc/Actividades_Moviles
  (el proyecto está en la carpeta flutter_application_1_movil_app/taskflow)
- APK: https://github.com/BryanSLc/Actividades_Moviles/releases/download/v1.0.0/app-release.apk
- Problema que resuelve: un estudiante tiene actividades dispersas y
  necesita saber cuáles siguen pendientes. TaskFlow reúne sus tareas en una
  lista que se puede buscar y filtrar, y permite crear, editar y eliminar
  tareas.
- Usuario objetivo: estudiante que planifica entregas semanales.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](captures/01-lista.png)
![Detalle de una tarea](captures/02-detalle.png)
![Formulario y validación](captures/03-formulario.png)
![Error recuperable y Reintentar](captures/04-error.png)

- Listado: muestra las tareas que llegan de la API, con búsqueda por título y
  el filtro "Solo pendientes".
- Detalle: muestra título, descripción, prioridad, estado y usuario, con
  botones para completar, editar el título y eliminar.
- Formulario: valida que el título y la descripción no estén vacíos y
  muestra los mensajes de error en rojo antes de guardar.
- Error: cuando no hay conexión se muestra "Revisa tu conexión a internet."
  y el botón Reintentar vuelve a cargar la lista sin reiniciar la app.

## 3. Cómo funciona
- Arquitectura: View -> ViewModel -> Repository -> TaskApiService -> API.
- API y endpoint utilizado: JSONPlaceholder,
  GET https://jsonplaceholder.typicode.com/todos?userId=1.
  También se usan POST /todos, PATCH /todos/{id} y DELETE /todos/{id}.
- Flujo comprobado: listar, abrir el detalle, crear una tarea y recuperar
  una carga fallida con Reintentar.
- Pruebas: [PEGA EL RESULTADO REAL: flutter analyze "No issues found!" y
  flutter test "All tests passed!" con el número de pruebas].
- Limitación conocida: JSONPlaceholder simula las escrituras. Responde como
  si guardara el cambio, pero no lo conserva: al actualizar la lista o
  reiniciar la app, las tareas vuelven a su valor original del servidor.
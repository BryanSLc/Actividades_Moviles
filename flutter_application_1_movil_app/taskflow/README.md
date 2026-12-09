# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.



## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Tareas de ejemplo
1. Analizar requerimientos (Alta, pendiente)
2. Diseñar bocetos de pantallas (Media, pendiente)
3. Documentar cronograma de trabajo y flujo de trabajo (Alta, completada)
4. Organizar el backlog (Alta, pendiente)
5. Revisar código (Media, pendiente)

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks         listar tareas
GET /tasks/:id     consultar detalle
POST /tasks        crear tarea
PATCH /tasks/:id   actualizar tarea
DELETE /tasks/:id  eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

TaskFlow muestra primero mis ocho tareas locales y, a continuación, las
tareas obtenidas de la API. A los ids remotos se les suma 1000 para que no
coincidan con los ids locales. Las tareas locales se definen en
LocalTaskRepository y las remotas se consultan con TaskApiService.
CombinedTaskRepository las une en una sola lista.


## Estados de la lista de tareas

La pantalla de tareas distingue cuatro situaciones. Todas se controlan desde
TasksViewModel, que avisa a la vista con notifyListeners.

- Carga: mientras se espera la respuesta, se muestra un indicador circular.
  Se activa con isLoading = true y evita lanzar dos consultas a la vez.
- Éxito: la respuesta contiene tareas y se dibuja una tarjeta por cada Task.
- Vacío: la consulta terminó bien pero la lista tiene cero tareas. Se muestra
  "Todavía no hay tareas para mostrar." y el botón Actualizar.
- Error: la consulta falló (red, servidor o formato). Se muestra "No se
  pudieron cargar las tareas." y el botón Reintentar. La excepción técnica
  se escribe solo en la consola.

Vacío y error son distintos: una lista vacía es una respuesta válida, y un
error significa que no sabemos qué tareas hay.

### Cómo provoqué cada estado
- Carga: limité la red a "Slow 4G" en las herramientas de Chrome (F12, pestaña
  Network) y actualicé la lista.
- Éxito: con internet, la lista muestra mis ocho tareas locales y las de la
  API del usuario 1.
- Error: con la app abierta, apagué el wifi y pulsé el ícono de actualizar.
- Reintento: encendí el wifi y pulsé Reintentar; la lista volvió sin
  reiniciar la aplicación.
- Vacío: cambié temporalmente TaskApiService.userId a 9999 y usé solo
  RemoteTaskRepository, porque ese usuario no tiene tareas. Después restauré
  userId = 1 y el repositorio combinado.

Limitación: marcar una tarea como completada solo cambia la copia en memoria.
Al actualizar, la lista se vuelve a pedir y esa marca se pierde. La
persistencia de cambios se estudiará en las sesiones de CRUD.



## Formulario de tareas

TaskFlow incluye una pantalla "Nueva tarea" (ruta /new), accesible desde el
botón flotante de la lista. El formulario valida los datos antes de preparar
una tarea nueva.

### Campos y validaciones
- Título: obligatorio, mínimo 3 caracteres. Mensajes: "Escribe un título para
  la tarea." y "El título debe tener al menos 3 caracteres."
- Descripción: obligatoria, mínimo 5 caracteres. Mensajes: "Describe
  brevemente la tarea." y "La descripción debe tener al menos 5 caracteres."
- Prioridad: lista desplegable con Alta, Media y Baja (por defecto Media).
- Fecha límite: opcional, se elige con showDatePicker. No se exige para
  guardar y se puede quitar.

### Cómo funciona
Form agrupa los campos y GlobalKey<FormState> permite llamar a validate()
antes de guardar. Cada TextFormField tiene un validator que devuelve un
mensaje si el dato es inválido y null si es válido. Los
TextEditingController permiten leer el texto y se liberan en dispose().
Al guardar, el formulario devuelve un TaskDraft a la lista con context.pop,
y la lista muestra un mensaje. Cancelar regresa sin mensaje.

Limitación: el formulario todavía no envía datos a la API ni agrega la tarea
a la lista. El mensaje verifica el retorno del borrador y no representa una
creación remota. La conexión con POST se hará en la sesión 10.


## CRUD de tareas (POST, PATCH y DELETE)

TaskFlow envía cambios a JSONPlaceholder y actualiza la lista solo después de
recibir una respuesta correcta.

### Operaciones
- Crear (POST /todos): el formulario "Nueva tarea" llama a createTask. La API
  responde HTTP 201. Se envían title, completed y userId.
- Editar (PATCH /todos/{id}): el botón "Editar título" del detalle abre un
  diálogo. Se envían title y completed. La API responde HTTP 200.
- Eliminar (DELETE /todos/{id}): el botón "Eliminar tarea" pide confirmación
  antes de llamar a deleteTask. La API responde HTTP 200.

### Flujo de cada operación
Pantalla -> TasksViewModel -> TaskRepository -> TaskApiService -> API.
El ViewModel espera la respuesta con await y solo después modifica su lista y
avisa con notifyListeners. Si la petición falla, se muestra un SnackBar de
error y no se muestra mensaje de éxito.

### Tareas locales y tareas de la API
Mis tareas propias (ids locales) no existen en el servidor, por lo que sus
cambios solo se guardan en memoria. Las tareas de la API (id desplazado en
1000) sí envían PATCH y DELETE con su id real. Al crear una tarea se envía el
POST, pero la tarea se conserva en el repositorio local porque la API no la
guarda.

### JSONPlaceholder simula las escrituras
La API responde como si hubiera guardado el cambio, pero no lo persiste. Al
actualizar la lista, los cambios hechos a tareas de la API vuelven a su valor
original. La descripción, la prioridad y la fecha límite del formulario no se
envían, porque la API solo conoce title, completed y userId.


## TaskFlow

Aplicación móvil hecha con Flutter para organizar tareas académicas.

Problema: un estudiante tiene actividades dispersas y necesita saber cuáles
siguen pendientes.
Usuario objetivo: estudiante que planifica entregas semanales.

### Funciones
- Lista de tareas con búsqueda por título y filtro "Solo pendientes".
- Detalle de cada tarea, con opción de marcarla como completada.
- Crear una tarea con un formulario validado.
- Editar el título y eliminar una tarea (con confirmación).
- Mensajes distintos para falta de conexión, espera agotada y errores HTTP,
  con botón Reintentar.
- Preferencia local del nombre del usuario en Configuración.

## Requisitos
- Flutter SDK (comprobar con: flutter doctor).
- Para Android: Android SDK y un emulador o un teléfono con depuración USB.
- Alternativa sin Android: el navegador Chrome (flutter run -d chrome).
- Conexión a internet, porque las tareas se consultan a una API pública.

## Instalación
1. Clonar el repositorio:
   git clone https://github.com/BryanSLc/Actividades_Moviles.git
2. Entrar a la carpeta del proyecto:
   cd Actividades_Moviles/flutter_application_1_movil_app/taskflow
3. Descargar las dependencias:
   flutter pub get
4. Ejecutar la aplicación:
   flutter run
   (o en el navegador: flutter run -d chrome)

El proyecto no necesita claves, tokens ni archivos de configuración privados.

## Arquitectura
View -> ViewModel -> Repository -> TaskApiService -> API.

- View (presentation): pantallas y widgets. Muestran datos y reciben toques.
- ViewModel (TasksViewModel): guarda el estado (carga, error, tareas,
  filtros) y avisa a las pantallas con notifyListeners. Provider se lo
  entrega a los widgets.
- Repository (TaskRepository): contrato para leer y modificar tareas.
  RemoteTaskRepository lo implementa con la API y traduce los errores a
  TaskFailure. LocalTaskRepository guarda tareas en memoria y se usa como
  respaldo y en pruebas.
- Service (TaskApiService): único lugar que conoce Dio, la URL y el formato
  HTTP.
- Modelo (Task): clase de datos con fromJson y copyWith.

Estructura de carpetas:

lib/
  main.dart
  app/taskflow_app.dart
  core/
    app_theme.dart
    task_failure.dart
    user_preferences.dart
    settings_screen.dart
  features/tasks/
    domain/task.dart
    data/
      task_repository.dart
      local_task_repository.dart
      remote_task_repository.dart
      task_api_service.dart
    presentation/
      tasks_view_model.dart
      task_list_screen.dart
      task_detail_screen.dart
      task_form_screen.dart
      task_search_controls.dart

Librerías: go_router (rutas), provider (estado), dio (HTTP) y
shared_preferences (preferencia local).

## API y limitaciones
- API: JSONPlaceholder, una API pública de práctica.
- URL base: https://jsonplaceholder.typicode.com
- Endpoints usados: GET /todos?userId=1, POST /todos, PATCH /todos/{id} y
  DELETE /todos/{id}. El valor de userId está en TaskApiService.userId.
- Campos JSON que llegan: userId, id, title y completed. TaskFlow convierte
  completed a isCompleted y completa por defecto description ("Sin
  descripción (API)") y priority ("Sin prioridad (API)").

Limitaciones conocidas:
- JSONPlaceholder simula las escrituras: responde como si guardara el cambio
  pero no lo conserva. Al actualizar la lista o reiniciar la app, las tareas
  vuelven a su valor original del servidor.
- Una tarea recién creada recibe un id que no existe en el servidor, por lo
  que editarla o eliminarla puede mostrar un mensaje de error.
- La API solo conoce title, completed y userId. La descripción y la prioridad
  del formulario no se envían.
- La fecha límite del formulario es opcional y solo se muestra en el
  formulario; no se guarda.
- El nombre de Configuración es una preferencia local y no sensible. No es
  una sesión autenticada y no se guardan contraseñas ni tokens.
- Los filtros solo cambian lo que se muestra; no consultan de nuevo la API.

## Pruebas
- flutter analyze (análisis estático: debe terminar sin errores).
- flutter test (pruebas que no dependen de internet).

Las pruebas usan FakeTaskRepository, un repositorio en memoria, y cubren la
conversión de JSON, el estado del ViewModel, la validación del formulario y
el estado vacío de la lista.

## Capturas
Lista, detalle, formulario y manejo de errores:

![Lista de tareas](docs/screenshots/lista.png)
![Detalle de una tarea](docs/screenshots/detalle.png)
![Formulario con errores de validación](docs/screenshots/formulario.png)
![Manejo de errores con Reintentar](docs/screenshots/error.png)
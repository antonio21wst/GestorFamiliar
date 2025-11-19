# Gestor Familiar - Plataforma Colaborativa del Hogar

Una aplicación móvil desarrollada en **Flutter** diseñada para simplificar la organización y comunicación familiar. Permite a los miembros de un hogar gestionar tareas, compras, eventos y comunicarse en tiempo real, todo sincronizado a través de una identificación familiar única.

## Equipo

- **José Antonio Coyotzi Juárez**
- **Jose Erik Varela Tepox**
- **Nahum Gonzalez Franco**
- **Cristian Arturo Tlalmis Flores**

## Características Principales

### Gestión de Tareas

- **Asignación de Tareas:** Asigna responsabilidades a miembros específicos de la familia.
- **Seguimiento:** Marca tareas como completadas con actualización visual inmediata (tachado).
- **Limpieza:** Funcionalidad para eliminar todas las tareas completadas de una sola vez.
- **Orden Inteligente:** Las tareas pendientes aparecen primero, ordenadas por fecha de creación.

### Lista de Compras Colaborativa

- **Sincronización Real:** Añade ítems y ve cómo aparecen en los dispositivos de todos al instante.
- **Checklist:** Marca productos mientras estás en el supermercado.
- **Limpieza Rápida:** Botón en la barra superior para borrar todos los artículos comprados.
- **Ordenamiento Local:** Los ítems no comprados siempre aparecen arriba.

### Calendario de Eventos

- **Visualización Mensual:** Calendario interactivo para ver la agenda familiar.
- **Manejo de Fechas:** Solución robusta para zonas horarias (guarda eventos en UTC mediodía para evitar errores de "un día antes").
- **Marcadores:** Indicadores visuales en los días que tienen eventos programados.

### Chat Familiar

- **Mensajería Instantánea:** Chat grupal exclusivo para los miembros de la familia.
- **Identificación Visual:** Diferenciación clara entre mensajes propios ("Tú", alineados a la derecha) y de otros miembros (Nombre, alineados a la izquierda).

---

## Tecnologías Utilizadas

- **Frontend:** [Flutter](https://flutter.dev/) (Dart)
- **Backend (BaaS):** [Firebase](https://firebase.google.com/)
  - **Authentication:** Registro y Login por correo/contraseña.
  - **Cloud Firestore:** Base de datos NoSQL en tiempo real.
- **Gestión de Estado:** `provider`
- **UI/UX:**
  - Diseño personalizado con paleta de colores (Verde #6BAA9E, Azul Verdoso #7FB8B3).
  - `table_calendar` para la gestión de fechas.
  - `flutter_local_notifications` (configurado para soporte Android).

---

## Instalación y Configuración

### Prerrequisitos

- Flutter SDK instalado (`flutter doctor` para verificar).
- Una cuenta de Google para Firebase.
- Dispositivo Android o Emulador configurado.

### Pasos

1.  **Clonar el repositorio:**

2.  **Instalar dependencias:**

    ```bash
    flutter pub get
    ```

3.  **Configurar Firebase:**

    - Crea un proyecto en la [Consola de Firebase](https://console.firebase.google.com/).
    - Usa `flutterfire configure` en tu terminal para vincular tu app (o descarga el `google-services.json` y colócalo en `android/app/`).
    - Habilita **Authentication** (Email/Password).
    - Crea una base de datos en **Firestore Database**.

4.  **Configuración de Android (Importante):**
    Este proyecto utiliza características modernas de Java. Asegúrate de que tu `android/app/build.gradle.kts` tenga habilitado el _desugaring_:

    ```kotlin
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        // ...
    }
    dependencies {
        coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    }
    ```

5.  **Ejecutar la aplicación:**
    ```bash
    flutter run
    ```

---

## Generar APK

Para generar el archivo instalable para Android:

```bash
flutter build apk
```

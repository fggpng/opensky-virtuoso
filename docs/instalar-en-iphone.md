# Instalar OpenSky en el iPhone (TestFlight)

La app de iOS se llama **Telescopio GoTo** en App Store Connect («GoTo» bajo el ícono). Está hecha
para **iOS 27** y pensada para el **iPhone 16 Pro Max**, pero funciona en cualquier iPhone con iOS 27.

Se distribuye por **TestFlight, solo en pruebas internas**: únicamente la cuenta de Apple Developer
del dueño la ve y la instala. No pasa por la revisión de la App Store ni aparece en ella.

En esta guía, **Configuración** es la app de ajustes del iPhone (en España se llama «Ajustes»).

## Cómo llega cada versión

- Cada publicación en `main` crea la versión 1.0.N: el APK en GitHub y, a la vez, la app firmada
  subida a TestFlight (flujo «Compilar y publicar APK», `ios/scripts/testflight.sh`).
- Cada compilación de TestFlight caduca a los **90 días**. El flujo **TestFlight** vuelve a subir la
  última versión el día 1 de cada mes, así la instalada nunca caduca. También se lanza a mano desde
  GitHub › Actions › TestFlight › *Run workflow*.
- GitHub pausa las tareas programadas de un repositorio sin cambios durante 60 días y avisa por
  correo; se reactiva en Actions › TestFlight › *Enable workflow*.

La firma usa estos secretos del repositorio (Settings › Secrets and variables › Actions):
`APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` y `ASC_KEY_P8` (clave de la API de App Store Connect
con rol Admin).

## Instalar

1. En App Store Connect › **Telescopio GoTo** › **TestFlight** › **Pruebas internas**, crea un grupo
   (por ejemplo «Yo») y agrégate.
2. En el iPhone instala **TestFlight** desde la App Store y abre la invitación que llega por correo
   (o la que aparece directamente en TestFlight con la misma cuenta de Apple).
3. Pulsa **Instalar**. En la ficha de la app en TestFlight activa **Actualizaciones automáticas**.

Si antes tenías la versión instalada con Sideloadly, bórrala primero (se pierden sus ajustes) y
desactiva el Modo de desarrollador en Configuración › Privacidad y seguridad: ya no hace falta.

## Primer arranque

iOS pedirá tres permisos; acéptalos:

- **Ubicación (al usar la app)**: latitud y longitud del sitio. Con la montura conectada también
  mantiene viva la sesión con la pantalla bloqueada (verás el indicador azul).
- **Red local**: imprescindible para hablar con la montura y para Stellarium. Si lo rechazaste:
  Configuración › Privacidad y seguridad › Red local › OpenSky.
- **Live Activities**: el estado y el botón DETENER en la pantalla bloqueada y la Dynamic Island.

## Conectar la montura

1. Enciende la Virtuoso GTi.
2. En la app, **Inicio › Conectar por la Wi-Fi de la montura**: une el iPhone a la red
   **SynScan_…** (la primera vez iOS pide confirmarlo) y se conecta. iOS dirá «Sin conexión a
   Internet»: es normal.
3. Si no logra unirse, únete a mano en **Configuración › Wi-Fi** y vuelve a pulsar el botón.

Sin la montura, **Probar con el simulador** responde a los mismos comandos.

## Extras del iPhone 16 Pro Max

- **Botón de Acción**: Configuración › Botón de Acción › **Atajo** › OpenSky › **Detener telescopio**.
  Una pulsación detiene los motores aunque la app esté en segundo plano.
- **Centro de control**: mantén pulsado, «Añadir un control» › OpenSky › **Detener telescopio**.
- **Siri**: «Detén el telescopio con OpenSky».
- **Live Activity**: mientras la montura está conectada, la Dynamic Island muestra el estado
  (GoTo, siguiendo, quieta) y la altura; al expandirla, el objetivo y el botón DETENER.

## Modo nocturno

**Más › Modo nocturno (rojo)** pasa toda la app a rojo sobre negro (también la barra de pestañas,
los interruptores y la Live Activity) y oculta la barra de estado. Los menús y avisos del sistema
no se pueden teñir desde una app; para que todo el iPhone quede en rojo:

1. **Configuración › Accesibilidad › Pantalla y tamaño del texto › Filtros de colores**: actívalo,
   elige **Tinte de color** y lleva la intensidad y el tono al rojo.
2. **Configuración › Accesibilidad › Función rápida de accesibilidad** › **Filtros de colores**.

Con eso, tres clics en el botón lateral ponen o quitan el rojo en todo el teléfono. Baja también
el brillo al mínimo.

## Actualizar

TestFlight instala sola cada versión nueva si activaste las actualizaciones automáticas; si no,
ábrela y pulsa **Actualizar**. Se conservan los datos.

## Diferencias con Android

| | Android | iOS |
|---|---|---|
| Unirse a la Wi-Fi SynScan | La app la pide sola | La app la pide sola (iOS lo confirma) |
| Con la pantalla bloqueada | Servicio en primer plano | Ubicación en segundo plano (indicador azul) |
| Actualizaciones | Desde la app | TestFlight (automáticas) |
| DETENER sin abrir la app | Notificación | Live Activity, botón de Acción, Centro de control, Siri |
| Brújula | Modelo magnético WMM de Android | Declinación de iOS (rumbo verdadero − magnético) |

# Ionic GPS App

Demo de geolocalización con **Ionic + Angular (standalone components) + Capacitor**.

![Vista previa de la app Ionic GPS](./screenshots/ionic-gps-mockup.png)

> La imagen es un mockup ilustrativo de cómo se ve la pantalla principal: toolbar azul de Ionic, card con los datos de ubicación y dos botones de acción. La app real se ve así al correrla en un dispositivo o emulador.

---

## Índice

1. [Qué hace la app](#qué-hace-la-app)
2. [Estructura del proyecto](#estructura-del-proyecto)
3. [Requisitos previos](#requisitos-previos)
4. [Instalación](#instalación)
5. [Configurar permisos nativos](#configurar-permisos-nativos)
6. [Ejecutar la app](#ejecutar-la-app)
7. [Cómo funciona el código](#cómo-funciona-el-código)
8. [Solución de problemas](#solución-de-problemas)

---

## Qué hace la app

Una sola pantalla (`HomePage`) con:

- **Obtener ubicación actual**: botón que llama a `Geolocation.getCurrentPosition()` una sola vez y muestra latitud, longitud, precisión y hora.
- **Iniciar / Detener seguimiento**: botón que activa `Geolocation.watchPosition()` y va actualizando la posición en tiempo real mientras te movés (cada vez que cambia la posición según la precisión configurada).
- Manejo centralizado de permisos y errores en `GpsService`, expuesto como observables de RxJS (`position$`, `error$`) para que cualquier componente pueda suscribirse.

## Estructura del proyecto

```
ionic-gps/
├── package.json
├── capacitor.config.ts
├── android-permissions.xml     # copiar dentro de AndroidManifest.xml
├── ios-permissions.plist       # copiar dentro de Info.plist
├── screenshots/
│   └── ionic-gps-mockup.png
└── src/app/
    ├── services/
    │   └── gps.service.ts      # lógica de GPS (permisos, getPosition, watch)
    └── home/
        ├── home.page.ts
        ├── home.page.html
        └── home.page.scss
```

## Requisitos previos

- Node.js 18+ y npm
- Ionic CLI: `npm install -g @ionic/cli`
- Para compilar a Android: Android Studio + JDK 17 (o el que traiga embebido Android Studio) + un dispositivo/emulador con Google Play Services
- Para compilar a iOS: macOS + Xcode

## Instalación

```bash
npm install
npx cap sync
```

`npx cap sync` copia la configuración web al proyecto nativo y actualiza los plugins (`@capacitor/geolocation` incluido). **Hay que correrlo de nuevo cada vez que se instala o actualiza un plugin nativo.**

## Configurar permisos nativos

### Android

Abrí `android/app/src/main/AndroidManifest.xml` y pegá, dentro de la etiqueta `<manifest>` (antes de `<application>`), el contenido de `android-permissions.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

### iOS

Abrí `ios/App/App/Info.plist` y pegá el contenido de `ios-permissions.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Esta app necesita tu ubicación para mostrarte contenido cercano</string>
```

Sin este paso, la app va a fallar (o directamente crashear en iOS) al pedir la ubicación, porque el sistema operativo exige declarar por qué se usa el GPS.

## Ejecutar la app

```bash
# En el navegador (usa la geolocalización del navegador, pide permiso ahí mismo)
npm start

# Android, con dispositivo o emulador ya conectado (adb devices)
npm run android

# iOS (solo en macOS)
npm run ios
```

Para generar el instalable de Android:

```bash
npx cap open android
# y desde Android Studio: Build > Generate Signed Bundle / APK
```

## Cómo funciona el código

**`gps.service.ts`** centraliza toda la lógica:

```typescript
async ensurePermissions(): Promise<boolean> {
  let status = await Geolocation.checkPermissions();
  if (status.location !== 'granted') {
    status = await Geolocation.requestPermissions();
  }
  return status.location === 'granted';
}
```

- `getCurrentPosition()` pide permiso si hace falta y devuelve una sola lectura de posición.
- `watchPosition()` inicia un listener continuo (guardando el `watchId` para poder cancelarlo después).
- `clearWatch()` cancela el listener — **fundamental llamarlo al salir de la pantalla**, si no el GPS sigue activo en segundo plano.

**`home.page.ts`** se suscribe a `position$` y `error$` del servicio y llama a `ngOnDestroy()` para limpiar el watch automáticamente.

## Solución de problemas

- **"El permiso de ubicación fue denegado"**: en Android, andá a Ajustes → Apps → (tu app) → Permisos → Ubicación, y habilitalo manualmente si lo rechazaste antes.
- **La posición no se actualiza en el emulador**: los emuladores de Android Studio no tienen GPS real; hay que simular una ruta desde los controles extendidos del emulador (ícono de los tres puntos → Location).
- **Falla el build de Android (`assembleDebug`/`assembleRelease`)**: revisar que Java/Gradle tengan memoria suficiente. Si la build falla con `Gradle build daemon disappeared unexpectedly` en una PC con poca RAM (8 GB), bajar la memoria del daemon en `android/gradle.properties`:

  ```properties
  org.gradle.jvmargs=-Xmx2560M -XX:MaxMetaspaceSize=512m
  org.gradle.parallel=false
  ```

  y luego `./gradlew --stop` antes de reintentar.

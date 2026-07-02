# Ionic GPS App

Demo de geolocalización con **Ionic + Angular (standalone components) + Capacitor**.

## Estructura

```
ionic-gps/
├── package.json
├── capacitor.config.ts
├── android-permissions.xml     # copiar dentro de AndroidManifest.xml
├── ios-permissions.plist       # copiar dentro de Info.plist
└── src/app/
    ├── services/gps.service.ts # lógica de GPS (permisos, getPosition, watch)
    └── home/
        ├── home.page.ts
        ├── home.page.html
        └── home.page.scss
```

## Instalación

```bash
npm install
npx cap sync
```

Luego copiar los permisos:
- Android: pegar el contenido de `android-permissions.xml` dentro de `<manifest>` en `android/app/src/main/AndroidManifest.xml`.
- iOS: pegar el contenido de `ios-permissions.plist` dentro de `ios/App/App/Info.plist`.

## Ejecutar

```bash
# navegador (permisos de ubicación del navegador)
npm start

# Android (con dispositivo/emulador conectado)
npm run android

# iOS (requiere macOS + Xcode)
npm run ios
```

## Qué hace la app

- **Obtener ubicación actual**: botón que llama a `Geolocation.getCurrentPosition()` una sola vez.
- **Iniciar/Detener seguimiento**: botón que activa `Geolocation.watchPosition()` y actualiza la posición en tiempo real vía un `BehaviorSubject` (RxJS).
- Maneja permisos (`checkPermissions` / `requestPermissions`) y errores de forma centralizada en `GpsService`.

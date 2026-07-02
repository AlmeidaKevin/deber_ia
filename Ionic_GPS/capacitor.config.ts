import { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.kevin.ioniagps',
  appName: 'ionic-gps-app',
  webDir: 'www',
  plugins: {
    Geolocation: {
      // Sin configuración extra necesaria; los permisos se piden en runtime
    },
  },
};

export default config;

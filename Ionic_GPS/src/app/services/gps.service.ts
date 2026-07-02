import { Injectable } from '@angular/core';
import { Geolocation, Position, PermissionStatus } from '@capacitor/geolocation';
import { BehaviorSubject, Observable } from 'rxjs';

export interface GpsError {
  code: string;
  message: string;
}

@Injectable({ providedIn: 'root' })
export class GpsService {
  private watchId: string | null = null;

  // Estado reactivo de la última posición conocida
  private positionSubject = new BehaviorSubject<Position | null>(null);
  position$: Observable<Position | null> = this.positionSubject.asObservable();

  private errorSubject = new BehaviorSubject<GpsError | null>(null);
  error$: Observable<GpsError | null> = this.errorSubject.asObservable();

  /** Verifica y, si hace falta, solicita permisos de ubicación */
  async ensurePermissions(): Promise<boolean> {
    let status: PermissionStatus = await Geolocation.checkPermissions();

    if (status.location !== 'granted') {
      status = await Geolocation.requestPermissions();
    }

    if (status.location !== 'granted') {
      this.errorSubject.next({
        code: 'PERMISSION_DENIED',
        message: 'El usuario no concedió permisos de ubicación',
      });
      return false;
    }

    return true;
  }

  /** Obtiene la posición actual una sola vez */
  async getCurrentPosition(): Promise<Position | null> {
    const allowed = await this.ensurePermissions();
    if (!allowed) return null;

    try {
      const position = await Geolocation.getCurrentPosition({
        enableHighAccuracy: true,
        timeout: 10000,
        maximumAge: 0,
      });
      this.positionSubject.next(position);
      this.errorSubject.next(null);
      return position;
    } catch (err: any) {
      this.errorSubject.next({
        code: 'POSITION_ERROR',
        message: err?.message ?? 'No se pudo obtener la ubicación',
      });
      return null;
    }
  }

  /** Inicia el seguimiento continuo de la posición (watch) */
  async startWatching(): Promise<void> {
    const allowed = await this.ensurePermissions();
    if (!allowed) return;

    if (this.watchId) return; // ya está corriendo

    this.watchId = await Geolocation.watchPosition(
      { enableHighAccuracy: true, timeout: 10000 },
      (position, err) => {
        if (position) {
          this.positionSubject.next(position);
          this.errorSubject.next(null);
        }
        if (err) {
          this.errorSubject.next({ code: 'WATCH_ERROR', message: err.message });
        }
      }
    );
  }

  /** Detiene el seguimiento continuo */
  async stopWatching(): Promise<void> {
    if (this.watchId) {
      await Geolocation.clearWatch({ id: this.watchId });
      this.watchId = null;
    }
  }

  get isWatching(): boolean {
    return this.watchId !== null;
  }
}

import { Component, OnDestroy, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonicModule } from '@ionic/angular';
import { Position } from '@capacitor/geolocation';
import { GpsService, GpsError } from '../services/gps.service';

@Component({
  selector: 'app-home',
  standalone: true,
  imports: [CommonModule, IonicModule],
  templateUrl: './home.page.html',
  styleUrls: ['./home.page.scss'],
})
export class HomePage implements OnInit, OnDestroy {
  position: Position | null = null;
  error: GpsError | null = null;
  loading = false;
  watching = false;

  constructor(private gps: GpsService) {}

  ngOnInit() {
    this.gps.position$.subscribe((pos) => (this.position = pos));
    this.gps.error$.subscribe((err) => (this.error = err));
  }

  async obtenerUbicacionActual() {
    this.loading = true;
    await this.gps.getCurrentPosition();
    this.loading = false;
  }

  async toggleSeguimiento() {
    if (this.gps.isWatching) {
      await this.gps.stopWatching();
      this.watching = false;
    } else {
      await this.gps.startWatching();
      this.watching = true;
    }
  }

  ngOnDestroy() {
    this.gps.stopWatching();
  }
}

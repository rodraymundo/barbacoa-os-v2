import { Component, HostListener, inject, signal } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from './core/auth.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  template: `
    @if (auth.sesion(); as s) {
      <header class="topbar">
        <span class="marca">Barbacoa OS</span>
        <nav>
          @if (s.rol === 'ADMIN') {
            <a routerLink="/admin" routerLinkActive="activo" [routerLinkActiveOptions]="{ exact: true }">Dashboard</a>
            <a routerLink="/admin/productos" routerLinkActive="activo">Productos</a>
            <a routerLink="/admin/mesas" routerLinkActive="activo">Mesas y QR</a>
          }
          @if (s.rol === 'ADMIN' || s.rol === 'COCINA') {
            <a routerLink="/cocina" routerLinkActive="activo">Cocina</a>
          }
          @if (s.rol === 'ADMIN' || s.rol === 'MESERO') {
            <a routerLink="/mesero" routerLinkActive="activo">Mesero</a>
          }
                    @if (s.rol === 'ADMIN' || s.rol === 'MESERO') {
            <a routerLink="/historial" routerLinkActive="activo">Historial</a>
          }
          <a routerLink="/soporte" routerLinkActive="activo">Soporte</a>
        </nav>
        <a class="usuario" routerLink="/perfil" routerLinkActive="activo-perfil">{{ s.nombre }}</a>
        <button class="btn ghost chico" (click)="auth.logout()">Cerrar sesión</button>
      </header>
    }
    @if (!enLinea()) {
      <div class="sin-red" role="status">Sin conexión: puedes ver la aplicación, pero no cargar ni guardar datos.</div>
    }
    <main><router-outlet /></main>
    <footer class="pie"><a routerLink="/terminos">Términos y condiciones</a></footer>
  `,
  styles: [`
    .topbar { display: flex; align-items: center; gap: 22px; padding: 0 22px; height: 56px;
      background: var(--vino); color: #fff; position: sticky; top: 0; z-index: 10; }
    .marca { font-weight: 800; font-size: 1.15rem; letter-spacing: .2px; }
    nav { display: flex; gap: 4px; flex: 1; }
    nav a { color: #f3dcd9; text-decoration: none; padding: 8px 12px; border-radius: 8px; font-weight: 600; }
    nav a:hover { background: rgba(255,255,255,.12); }
    nav a.activo { background: var(--ambar); color: #2b2100; }
    .usuario { font-size: .9rem; opacity: .9; color: #fff; text-decoration: none; }
    .usuario:hover, .usuario.activo-perfil { text-decoration: underline; }
    .sin-red { background: #b26a00; color: #fff; text-align: center; padding: 6px 12px; font-size: .9rem; }
    .pie { text-align: center; padding: 18px; font-size: .85rem; }
    .pie a { color: var(--suave); }
    .topbar .btn.ghost { color: #fff; }
    @media (max-width: 760px) { .topbar { flex-wrap: wrap; height: auto; padding: 8px 12px; gap: 8px; } nav { flex-wrap: wrap; order: 3; width: 100%; } }
  `]
})
export class AppComponent {
  auth = inject(AuthService);
  enLinea = signal(navigator.onLine);

  @HostListener('window:online') alVolver() { this.enLinea.set(true); }
  @HostListener('window:offline') alPerder() { this.enLinea.set(false); }
}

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
            <a routerLink="/historial" routerLinkActive="activo">Historial</a>
          }
        </nav>
        <div class="perfil">
          <button type="button" class="avatar" (click)="alternarMenu($event)" aria-haspopup="menu"
                  [attr.aria-expanded]="menu()" aria-label="Menú de perfil">
            <svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7"/>
            </svg>
          </button>
          @if (menu()) {
            <div class="menu" role="menu">
              <div class="quien"><strong>{{ s.nombre }}</strong><small>{{ s.rol }}</small></div>
              <a role="menuitem" routerLink="/perfil" (click)="menu.set(false)">Mi perfil</a>
              <a role="menuitem" routerLink="/soporte" (click)="menu.set(false)">Soporte técnico</a>
              <button role="menuitem" type="button" (click)="salir()">Cerrar sesión</button>
            </div>
          }
        </div>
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
    .perfil { position: relative; }
    .avatar { width: 40px; height: 40px; border-radius: 50%; border: 2px solid rgba(255,255,255,.7); background: rgba(255,255,255,.12);
      color: #fff; display: grid; place-items: center; cursor: pointer; }
    .avatar:hover { background: rgba(255,255,255,.25); }
    .menu { position: absolute; right: 0; top: 48px; min-width: 220px; background: #fff; color: var(--texto); border-radius: 12px;
      box-shadow: 0 8px 24px rgba(0,0,0,.22); padding: 6px; display: flex; flex-direction: column; z-index: 30; }
    .quien { padding: 10px 12px; border-bottom: 1px solid var(--borde); margin-bottom: 4px; display: flex; flex-direction: column; }
    .quien small { color: var(--suave); }
    .menu a, .menu button { text-align: left; padding: 10px 12px; border-radius: 8px; border: 0; background: none; font: inherit;
      color: var(--texto); text-decoration: none; cursor: pointer; }
    .menu a:hover, .menu button:hover { background: var(--fondo); }
    .menu button { color: var(--alerta); font-weight: 600; }
    .sin-red { background: #b26a00; color: #fff; text-align: center; padding: 6px 12px; font-size: .9rem; }
    .pie { text-align: center; padding: 18px; font-size: .85rem; }
    .pie a { color: var(--suave); }
    /* Celular: arriba solo marca y perfil; la navegación pasa a una barra inferior */
    @media (max-width: 760px) {
      .topbar { height: 54px; padding: 0 14px; gap: 10px; }
      .marca { flex: 1; }
      nav { position: fixed; left: 0; right: 0; bottom: 0; z-index: 15; background: #fff; border-top: 1px solid var(--borde);
        box-shadow: 0 -2px 10px rgba(0,0,0,.08); padding: 6px 4px calc(6px + env(safe-area-inset-bottom));
        justify-content: space-around; gap: 2px; overflow-x: auto; }
      nav a { color: var(--suave); flex: 1; min-width: 64px; text-align: center; font-size: .78rem; padding: 8px 4px; white-space: nowrap; }
      nav a:hover { background: var(--fondo); }
      nav a.activo { background: transparent; color: var(--vino); box-shadow: inset 0 3px 0 var(--vino); border-radius: 0 0 8px 8px; }
      main { padding-bottom: 72px; }
      .pie { padding-bottom: 76px; }
    }
  `]
})
export class AppComponent {
  auth = inject(AuthService);
  enLinea = signal(navigator.onLine);
  menu = signal(false);

  @HostListener('window:online') alVolver() { this.enLinea.set(true); }
  @HostListener('window:offline') alPerder() { this.enLinea.set(false); }
  @HostListener('document:click') cerrarMenu() { this.menu.set(false); }
  @HostListener('document:keydown.escape') escape() { this.menu.set(false); }

  alternarMenu(e: Event) { e.stopPropagation(); this.menu.update(v => !v); }
  salir() { this.menu.set(false); this.auth.logout(); }
}

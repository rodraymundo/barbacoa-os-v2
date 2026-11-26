import { Component, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ApiService } from '../core/api.service';
import { AuthService } from '../core/auth.service';

@Component({
  selector: 'app-perfil',
  standalone: true,
  imports: [FormsModule, RouterLink],
  template: `
    <h1>Mi perfil</h1>
    @if (auth.sesion(); as s) {
      <div class="layout">
        <section class="card datos">
          <h3>Datos de la cuenta</h3>
          <p><strong>Nombre:</strong> {{ s.nombre }}</p>
          <p><strong>Usuario:</strong> {{ s.username }}</p>
          <p><strong>Rol:</strong> {{ s.rol }}</p>
          <a routerLink="/terminos">Términos y condiciones</a>
        </section>

        <form class="card" (ngSubmit)="guardar()" #f="ngForm">
          <h3>Cambiar contraseña</h3>
          @if (mensaje) { <p class="exito" role="status">{{ mensaje }}</p> }
          @if (error) { <p class="error" role="alert">{{ error }}</p> }
          <div class="campo"><label for="a">Contraseña actual</label>
            <input id="a" name="a" type="password" [(ngModel)]="actual" required autocomplete="current-password"></div>
          <div class="campo"><label for="n">Nueva contraseña (mínimo 8 caracteres)</label>
            <input id="n" name="n" type="password" [(ngModel)]="nueva" required minlength="8" maxlength="72" autocomplete="new-password"></div>
          <div class="campo"><label for="c">Confirmar nueva contraseña</label>
            <input id="c" name="c" type="password" [(ngModel)]="confirmar" required autocomplete="new-password"></div>
          <button class="btn" [disabled]="f.invalid || enviando">{{ enviando ? 'Guardando...' : 'Guardar contraseña' }}</button>
        </form>
      </div>
    }
  `,
  styles: [`
    .layout { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 18px; align-items: start; }
    .datos p { margin: 6px 0; }
    .datos a { display: inline-block; margin-top: 10px; }
  `]
})
export class PerfilComponent {
  auth = inject(AuthService);
  private api = inject(ApiService);
  actual = ''; nueva = ''; confirmar = '';
  mensaje = ''; error = ''; enviando = false;

  guardar() {
    this.mensaje = ''; this.error = '';
    if (this.nueva !== this.confirmar) { this.error = 'Las contraseñas no coinciden'; return; }
    if (this.nueva === this.actual) { this.error = 'La nueva contraseña debe ser distinta a la actual'; return; }
    this.enviando = true;
    this.api.cambiarPassword(this.actual, this.nueva).subscribe({
      next: () => {
        this.enviando = false;
        this.mensaje = 'Contraseña actualizada';
        this.actual = this.nueva = this.confirmar = '';
      },
      error: e => {
        this.enviando = false;
        this.error = e.status === 0 ? 'No hay conexión con el servidor' : (e.error?.error ?? 'No se pudo cambiar la contraseña');
      }
    });
  }
}

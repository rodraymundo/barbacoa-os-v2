import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { TERMINOS } from '../terminos';

@Component({
  selector: 'app-terminos',
  standalone: true,
  imports: [RouterLink],
  template: `
    <article class="card caja">
      <h1>Términos y condiciones de uso</h1>
      <p class="suave">Barbacoa OS</p>
      @for (t of terminos; track t.titulo) {
        <h3>{{ t.titulo }}</h3>
        <p>{{ t.texto }}</p>
      }
      <a class="btn ghost" routerLink="/login">Volver</a>
    </article>
  `,
  styles: [`
    .caja { max-width: 760px; margin: 24px auto; padding: 24px 28px; }
    .suave { color: var(--suave); margin-top: -8px; }
    h3 { margin-bottom: 4px; }
    p { line-height: 1.5; }
    a.btn { display: inline-block; margin-top: 12px; text-decoration: none; }
  `]
})
export class TerminosComponent {
  terminos = TERMINOS;
}

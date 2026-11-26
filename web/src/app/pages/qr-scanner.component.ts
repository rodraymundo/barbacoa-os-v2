import { AfterViewInit, Component, ElementRef, EventEmitter, OnDestroy, Output, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';

/** Escáner de QR con la cámara del dispositivo (BarcodeDetector). Si no hay soporte, permite escribir el código. */
@Component({
  selector: 'app-qr-scanner',
  standalone: true,
  imports: [FormsModule],
  template: `
    <div class="fondo" role="dialog" aria-modal="true" aria-label="Escanear código QR">
      <div class="caja">
        <header>
          <strong>Escanear QR de la mesa</strong>
          <button type="button" class="btn ghost chico" (click)="cerrar.emit()">Cerrar</button>
        </header>
        @if (soportado && !fallo) {
          <div class="visor">
            <video #video playsinline muted autoplay></video>
            <div class="marco"></div>
          </div>
          <p class="ayuda">Apunta la cámara al código QR de la mesa.</p>
        } @else {
          <p class="error" role="alert">{{ motivo }}</p>
        }
        <form (ngSubmit)="usarManual()" class="manual">
          <label for="cod">O escribe el código de la mesa</label>
          <div class="fila">
            <input id="cod" name="cod" [(ngModel)]="manual" placeholder="BARBACOA-MESA-1" autocomplete="off">
            <button class="btn" [disabled]="!manual.trim()">Abrir</button>
          </div>
        </form>
      </div>
    </div>
  `,
  styles: [`
    .fondo { position: fixed; inset: 0; background: rgba(0,0,0,.7); z-index: 100; display: grid; place-items: center; padding: 12px; }
    .caja { background: #fff; border-radius: 16px; width: 100%; max-width: 440px; padding: 16px; max-height: 96vh; overflow: auto; }
    header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; }
    .visor { position: relative; background: #000; border-radius: 12px; overflow: hidden; aspect-ratio: 1 / 1; }
    video { width: 100%; height: 100%; object-fit: cover; }
    .marco { position: absolute; inset: 18%; border: 3px solid var(--ambar); border-radius: 14px; box-shadow: 0 0 0 999px rgba(0,0,0,.35); }
    .ayuda { color: var(--suave); font-size: .9rem; text-align: center; }
    .manual { margin-top: 12px; }
    .fila { display: flex; gap: 8px; }
    .fila input { flex: 1; }
  `]
})
export class QrScannerComponent implements AfterViewInit, OnDestroy {
  @Output() codigo = new EventEmitter<string>();
  @Output() cerrar = new EventEmitter<void>();
  @ViewChild('video') video?: ElementRef<HTMLVideoElement>;

  soportado = 'BarcodeDetector' in window && !!navigator.mediaDevices?.getUserMedia;
  fallo = false;
  motivo = 'Este navegador no puede leer QR con la cámara. Escribe el código de la mesa.';
  manual = '';

  private stream?: MediaStream;
  private timer?: ReturnType<typeof setInterval>;
  private terminado = false;

  async ngAfterViewInit() {
    if (!this.soportado) return;
    try {
      this.stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: 'environment' }, audio: false });
      const el = this.video?.nativeElement;
      if (!el) return;
      el.srcObject = this.stream;
      await el.play();
      const detector = new (window as any).BarcodeDetector({ formats: ['qr_code'] });
      this.timer = setInterval(async () => {
        if (this.terminado || el.readyState < 2) return;
        try {
          const r = await detector.detect(el);
          if (r.length && r[0].rawValue) this.emitir(r[0].rawValue);
        } catch { /* un cuadro sin QR no es error */ }
      }, 250);
    } catch {
      this.fallo = true;
      this.motivo = 'No se pudo usar la cámara. Revisa el permiso del navegador o escribe el código de la mesa.';
    }
  }

  private emitir(valor: string) {
    if (this.terminado) return;
    this.terminado = true;
    this.detener();
    this.codigo.emit(valor.trim());
  }

  usarManual() {
    if (this.manual.trim()) this.emitir(this.manual);
  }

  private detener() {
    clearInterval(this.timer);
    this.stream?.getTracks().forEach(t => t.stop());
  }

  ngOnDestroy() { this.detener(); }
}

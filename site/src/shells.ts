import { reducedMotion } from './motion';
import { runHello, type WebPage } from './hello';

export type ShellName = 'window' | 'terminal' | 'web' | 'service';
interface Shell { readonly command: string; readonly says: string }

const shells: Readonly<Record<ShellName, Shell>> = {
  window: { command: 'ferro build --plugger plugger.lock hello.ferro -o hello', says: 'A Mac window, in 34 KB.' },
  terminal: { command: 'ferro build --plugger plugger.tui.lock hello.ferro -o hello', says: 'A terminal program, in 68 KB.' },
  web: { command: 'ferro build --target wasm32 --plugger plugger.lock hello.ferro -o hello.wasm', says: 'WebAssembly, running here now.' },
  service: { command: 'ferro build --plugger plugger.daemon.lock hello.ferro -o hello', says: 'A service with no screen, in 68 KB.' }
};
const isShell = (name: string | undefined): name is ShellName => name !== undefined && name in shells;

export interface Bench {
  readonly tool: HTMLElement;
  readonly head: HTMLImageElement;
  readonly tray: HTMLElement;
  readonly output: HTMLElement;
  readonly command: HTMLElement;
  readonly says: HTMLElement;
}

/** Slides an element from where `from` is to its own place. */
function slide(element: HTMLElement, from: DOMRect, milliseconds: number): void {
  if (reducedMotion.matches) return;
  const to = element.getBoundingClientRect();
  if (to.width === 0) return;
  const start = `translate(${from.left - to.left}px, ${from.top - to.top}px) scale(${from.width / to.width})`;
  element.animate([{ transform: start }, { transform: 'translateX(9%)', offset: 0.72 }, { transform: 'none' }], { duration: milliseconds, easing: 'cubic-bezier(0.3, 0, 0.2, 1)' });
}

export function startBench({ tool, head, tray, output, command, says }: Bench): void {
  const buttons = [...tray.querySelectorAll<HTMLButtonElement>('button[data-shell]')];
  const frame = output.querySelector('iframe');
  let current: ShellName = 'window';

  const showWeb = (page: WebPage): void => { if (frame) frame.srcdoc = `<!doctype html><html lang="en"><title>${page.title}</title>${page.html}</html>`; };

  const fit = (name: ShellName, button: HTMLButtonElement, from: DOMRect): void => {
    if (name === current) return;
    const old = buttons.find(other => other.dataset['shell'] === current)?.querySelector('img');
    const left = head.getBoundingClientRect();
    const picture = button.querySelector('img');
    if (!picture) return;
    current = name;
    for (const other of buttons) other.setAttribute('aria-pressed', String(other === button));
    head.src = picture.src;
    head.height = picture.height;
    slide(head, from, 460);
    if (old) slide(old, left, 320);
    for (const block of output.querySelectorAll<HTMLElement>('[data-for]')) block.hidden = block.dataset['for'] !== name;
    command.textContent = shells[name].command;
    says.textContent = shells[name].says;
    if (name === 'web') runHello().then(showWeb, () => { says.textContent = 'This browser could not run the WebAssembly build.'; });
  };

  for (const button of buttons) {
    const name = button.dataset['shell'];
    const picture = button.querySelector('img');
    if (!isShell(name) || !picture) continue;
    let startX = 0, startY = 0, dragging = false, moved = false;
    button.addEventListener('pointerdown', event => {
      if (event.button !== 0 || name === current) return;
      [startX, startY, dragging, moved] = [event.clientX, event.clientY, true, false];
    });
    button.addEventListener('pointermove', event => {
      if (!dragging) return;
      const x = event.clientX - startX, y = event.clientY - startY;
      if (!moved && Math.hypot(x, y) < 6) return;
      if (!moved) { moved = true; button.setPointerCapture(event.pointerId); tool.dataset['ready'] = ''; }
      picture.style.transform = `translate(${x}px, ${y}px)`;
    });
    const end = (event: PointerEvent): void => {
      if (!dragging) return;
      dragging = false;
      if (!moved) return;
      const from = picture.getBoundingClientRect(), place = tool.getBoundingClientRect();
      picture.style.transform = '';
      delete tool.dataset['ready'];
      const over = event.type === 'pointerup' && from.left < place.right && from.right > place.left && from.top < place.bottom && from.bottom > place.top;
      if (over) fit(name, button, from); else slide(picture, from, 260);
    };
    button.addEventListener('pointerup', end);
    button.addEventListener('pointercancel', end);
    button.addEventListener('click', () => { if (moved) { moved = false; return; } fit(name, button, picture.getBoundingClientRect()); });
  }
}

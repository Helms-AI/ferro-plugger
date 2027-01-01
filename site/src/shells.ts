import { reducedMotion } from './motion';
import { runHello, type WebPage } from './hello';

export type ShellName = 'window' | 'terminal' | 'web' | 'service';
interface Shell { readonly command: string; readonly says: string }

const shells: Readonly<Record<ShellName, Shell>> = {
  window: { command: 'ferro build --plugger plugger.lock hello.ferro -o hello', says: 'A Mac window, in 34 KB.' },
  terminal: { command: 'ferro build --plugger plugger.tui.lock hello.ferro -o hello', says: 'A terminal program, in 68 KB.' },
  web: { command: 'ferro build --target wasm32 --plugger plugger.lock hello.ferro -o hello.wasm', says: 'WebAssembly, running below now.' },
  service: { command: 'ferro build --plugger plugger.daemon.lock hello.ferro -o hello', says: 'A service with no screen, in 68 KB.' }
};
const isShell = (name: string): name is ShellName => name in shells;

export interface Bench {
  /** The radio buttons. */
  readonly ends: HTMLElement;
  /** The pictures of the worker, one for each end. */
  readonly worker: HTMLElement;
  readonly output: HTMLElement;
  readonly command: HTMLElement;
  readonly says: HTMLElement;
}

export function startBench({ ends, worker, output, command, says }: Bench): void {
  const frame = output.querySelector('iframe');
  const spark = worker.querySelector('.spark');
  const showWeb = (page: WebPage): void => { if (frame) frame.srcdoc = `<!doctype html><html lang="en"><title>${page.title}</title>${page.html}</html>`; };

  const fit = (name: ShellName): void => {
    worker.dataset['shell'] = name;
    for (const picture of worker.querySelectorAll<HTMLElement>('[data-end]')) picture.toggleAttribute('data-on', picture.dataset['end'] === name);
    for (const block of output.querySelectorAll<HTMLElement>('[data-for]')) block.hidden = block.dataset['for'] !== name;
    command.textContent = shells[name].command;
    says.textContent = shells[name].says;
    if (spark && !reducedMotion.matches) spark.animate([{ opacity: 0, scale: 0.4 }, { opacity: 1, scale: 1, offset: 0.25 }, { opacity: 0, scale: 1.25 }], { duration: 520, easing: 'ease-out' });
    if (name === 'web') runHello().then(showWeb, () => { says.textContent = 'This browser could not run the WebAssembly build.'; });
  };
  ends.addEventListener('change', event => {
    if (event.target instanceof HTMLInputElement && isShell(event.target.value)) fit(event.target.value);
  });
  // A browser can restore an earlier choice when the visitor comes back.
  const chosen = ends.querySelector<HTMLInputElement>('input:checked');
  if (chosen && isShell(chosen.value) && chosen.value !== 'window') fit(chosen.value);
}

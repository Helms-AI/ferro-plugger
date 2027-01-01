import './fonts';
import './tokens.css';
import './base.css';
import './site.css';
import { startCopy } from './copy';
import { startInstall } from './install';
import { startMotion } from './motion';
import { startBench } from './shells';

startMotion();
startCopy();
startInstall();

const find = <T extends HTMLElement>(id: string, kind: new () => T): T => {
  const element = document.getElementById(id);
  if (!(element instanceof kind)) throw new Error(`The page has no #${id}`);
  return element;
};
startBench({ tool: find('tool', HTMLElement), head: find('head', HTMLImageElement), tray: find('tray', HTMLElement), output: find('output', HTMLElement), command: find('command', HTMLElement), says: find('says', HTMLElement) });

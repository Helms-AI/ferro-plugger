# What it doesn’t do

Know these before you build on Ferro Plugger.

- **The compiler doesn't check the seal.** Only `ferro-architect governance` and `verify` do. [Run one in CI](lockfile#the-compiler-doesn-t-check-it).
- **Direct calls skip the guard.** Only commands sent through `kernel_dispatch` are [checked](guard).
- **The HTML check is basic.** It looks for three patterns. It is not a full sanitiser.
- **Programs for Linux and Windows need linking there.** A Mac makes only the object file.
- **We ran five of the nine shells.** The four on [Linux, Windows and Workers](other-systems) compiled, but we didn't run them.
- **The service has no network port.** It reads standard input.
- **The download is for Apple silicon only.** On another system, build the command [from source](install#build-the-command-from-source).
- **Shells show HTML.** A terminal shows only its text.

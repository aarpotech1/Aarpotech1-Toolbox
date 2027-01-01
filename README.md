# AArpotech1 Toolbox

**The Swiss Army knife for Java code.**

The AARPOTECH developer toolbox, by Aarpotech1. Its engine room is
**Bnd** — the OSGi build toolbox by aQute — carried here as the
drivers, the code, and the tools: the bnd library, the launcher and
command tools, the repoindex tools, the resolver, and the Gradle
driver. Bnd's own update machinery (the aether fetcher and the JPM
installer) is NOT included, at Rick's order: this toolbox updates
the AARPOTECH way instead.

## Build on install, update and rebuild

House law: install, update and rebuild on every package.

- `./install.sh` — builds the toolbox on install (needs a JDK 8).
- `python3 update.py --feed <feed.json>` — checks the AARPOTECH
  update feed on GitHub; `--apply` downloads the new package,
  verifies its SHA-256 before installing it, and rebuilds.

## Credits

Bnd is Copyright (c) aQute SARL and its contributors, licensed
under the Apache License 2.0 (the LICENSE files ride inside the
modules under `bnd/`). See CREDITS.txt for the full acknowledgment.

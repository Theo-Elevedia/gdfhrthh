# Elevedia Code

Fork d'[OpenCode](https://github.com/anomalyco/opencode) (MIT, base v2.4.1) rebrandé pour Elevedia.
L'agent de code reste identique en interne ; l'identité visible, les chemins et le thème sont Elevedia.

## Identité

| Élément | Valeur |
| --- | --- |
| Binaire | `elevedia` |
| Config globale | `~/.config/elevedia/elevedia.json` (`elevedia.jsonc` accepté) |
| Config projet | `.elevedia/` à la racine du dépôt |
| Données / cache / état | `~/.local/share/elevedia`, `~/.cache/elevedia`, `~/.local/state/elevedia` |
| Thème par défaut | `elevedia` (navy `#06121a`, teal `#007C7F` / `#00A398`, orange `#FE6717`) |
| Variable d'override config | `ELEVEDIA_CONFIG_DIR` (l'ancienne `OPENCODE_CONFIG_DIR` reste lue) |

## Compatibilité volontaire

- Les fichiers `opencode.json` / `opencode.jsonc` et les dossiers `.opencode/` sont toujours lus en repli.
- Les variables d'environnement `OPENCODE_*` sont conservées : les renommer casserait les intégrations internes sans bénéfice visible.
- Le scope npm interne `@opencode/*`, les providers (`opencode`, OpenCode Console, OpenCode Go) et les endpoints `opencode.ai` sont inchangés : ce sont des services externes, pas la marque du produit.
- La mise à jour automatique est désactivée (`updatesDisabled` dans `packages/cli/src/services/updater.ts`) pour qu'un `elevedia` ne se remplace jamais par un `opencode` upstream.

## Lancer en développement

```bash
bun install
bun run --cwd packages/cli src/index.ts --version   # elevedia vlocal
bun run dev                                          # TUI
```

## Construire un binaire autonome

```bash
bun run --cwd packages/cli script/build.ts --single
# → packages/cli/dist/elevedia-<os>-<arch>/bin/elevedia
```

## Synchroniser avec l'upstream

```bash
git fetch upstream
git merge upstream/dev
```

Les conflits attendus sont concentrés dans : `packages/util/src/global.ts`,
`packages/core/src/config/discovery.ts`, `packages/core/src/app.ts`,
`packages/tui/src/logo.ts`, `packages/tui/src/theme/index.ts`,
`packages/tui/src/component/logo.tsx`, `packages/cli/src/commands/commands.ts`,
`packages/cli/script/build.ts`, `packages/cli/src/services/updater.ts`.

## Licence

MIT, comme l'œuvre d'origine. Le fichier `LICENSE` upstream est conservé.

## Installation

```bash
curl -fsSL https://raw.githubusercontent.com/Theo-Elevedia/elevedia-code/main/install.sh | bash
```

Binaire installé dans `~/.elevedia/bin/elevedia`. Version précise :
`curl -fsSL ... | bash -s -- --version 0.1.0`.

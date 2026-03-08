# Starship Prompt – Werkstatt Cheat Sheet

## Prompt felépítés

```
 ~/projects  main ~? REBASE 3/5 +12 -3  v1.22  v1.82  v0.3.1  mise:node@20  default 127 󰍛 43%  38%
⚡✦2 ↕3 ❯                                                                                          5s
├───────┘                                                                                    └─ jobb oldal
└─ alsó sor: jelzők + prompt karakter
```

## Felső sor (kontextus) – balról jobbra

| Elem              | Mikor látod                    | Példa               |
|-------------------|--------------------------------|----------------------|
| ` user@host`      | Csak SSH-n (lila háttér)       | ` adam@server`      |
| `~/path`           | Mindig (max 3 szint)           | `…/src/pkg`          |
| ` branch`         | Git repóban                    | ` main`             |
| `~?+⇡2`           | Git módosítások                | Lásd git jelek lent  |
| `REBASE 3/5`       | Git művelet közben             | `MERGE`, `BISECT`    |
| `+12 -3`           | Git diff sorok (metrics)       | Olive/rust szín      |
| ` v1.22`          | Go projekt (go.mod)            | ` v1.22.4`          |
| ` v1.82`          | Rust projekt (Cargo.toml)      | ` v1.82.0`          |
| ` v0.3.1`         | Csomag verzió                  | Muted, halvány       |
| `mise:tool@ver`    | Mise aktív tool verzió         | `mise:node@20`       |
| ` default`        | Docker context (nem-default)   | ` prod`             |
| `127`              | Exit code (csak hibánál)       | Lásd exit code-ok    |
| `󰍛 43%`            | RAM használat (75%+ felett)    | Muted                |
| ` 38%`            | Battery (50% alatt)            | 20% alatt bold rust  |

## Git status jelek

| Jel  | Jelentés                         |
|------|----------------------------------|
| `~`  | Módosított fájl (nem staged)     |
| `?`  | Untracked (új, nem git-ben)      |
| `+`  | Staged (kész commit-ra)          |
| `-`  | Törölt fájl                      |
| `✘`  | Merge conflict                   |
| `⇡3` | 3 commit-tal a remote előtt      |
| `⇣2` | 2 commit-tal a remote mögött     |

## Git state (művelet közben)

| Jelzés       | Mikor                                 |
|--------------|---------------------------------------|
| `REBASE 3/5` | Interactive rebase, 3. lépés az 5-ből |
| `MERGE`      | Merge folyamatban                     |
| `REVERT`     | Revert folyamatban                    |
| `CHERRY`     | Cherry-pick folyamatban               |
| `BISECT`     | Git bisect aktív                      |

## Alsó sor (jelzők → prompt karakter)

| Jel    | Jelentés                    | Mikor jelenik meg        |
|--------|-----------------------------|--------------------------|
| `⚡`   | Sudo session aktív          | `sudo -s` / `sudo -i`   |
| `✦2`   | 2 háttérfolyamat            | `ctrl+z` után            |
| `↕3`   | Shell mélység: 3            | Nested shell (2+ szint)  |
| `❯`    | Prompt karakter             | Mindig                   |

## Gyakori exit code-ok

| Kód   | Jelentés            |
|-------|---------------------|
| `1`   | Általános hiba      |
| `2`   | Rossz flag/szintax  |
| `126` | Nem futtatható      |
| `127` | Parancs nem found   |
| `130` | Ctrl+C megszakítás  |
| `137` | Killed (SIGKILL)    |
| `139` | Segfault            |

## Jobb oldal

| Elem          | Mikor              | Példa     |
|---------------|---------------------|-----------|
| ` 5s`        | Parancs > 2 sec     | ` 12s`   |

## Színek

| Szín      | Hex       | Hol                      | Mit jelent              |
|-----------|-----------|--------------------------|-------------------------|
| 🟢 olive  | `#a8c830` | `❯`, branch, git +sorok  | Minden OK / git         |
| 🔴 rust   | `#ff6b4a` | `❯`, status, git -sorok  | Hiba / figyelmeztetés   |
| 🟣 purple | `#8b5cf6` | Go, SSH, docker, mise    | Info / remote session   |
| ⚪ beige  | `#f5f1e8` | path                     | Semleges szöveg         |
| 🔘 muted  | `#585048` | duration, jobs, memory   | Halvány háttér infó     |

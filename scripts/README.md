# ~/.files/scripts/

DevOps/DevSecOps bash szkriptek. Werkstatt dark palettával, OS agnosztikus ahol lehetséges.

## Rendszer karbantartás

| Szkript | Leírás | Kapcsolók |
|---|---|---|
| `sys-update.sh` | Teljes rendszer frissítés (dnf/apt/apk + flatpak + mise + nvim + firmware) | `--reboot` |
| `docker-cleanup.sh` | Leállt konténerek, dangling image-ek, üres volume-ok törlése | `--force` |
| `container-update.sh` | Futó konténerek image frissítés ellenőrzése | `--pull` |
| `zen-update.sh` | Zen Browser frissítés /opt/zen/ mappába | `doas`-szal futtatni |

## Monitoring

| Szkript | Leírás | Kapcsolók |
|---|---|---|
| `health-check.sh` | HTTP szolgáltatás elérhetőség ellenőrzése | `--quiet` |
| `log-summary.sh` | Napi összefoglaló: SSH, kernel, konténerek, disk, load | `--hours N` |

## Biztonság

| Szkript | Leírás |
|---|---|
| `sec-audit.sh` | Nyitott portok, SSH konfig, tűzfal, disk, SUID, konténerek audit |
| `dnsleaktest.sh` | DNS leak teszt (külső tool) |

## Backup

| Szkript | Leírás | Cron |
|---|---|---|
| `vaultwarden-backup.sh` | Vaultwarden adatmentés rsync-kel | 03:00 |
| `gitea-backup.sh` | Gitea mentés rsync-kel | 03:15 |
| `immich-backup.sh` | Immich DB dump + upload rsync (link-dest) | 03:30 |

## Testreszabás

- **health-check.sh** – a `SERVICES` tömböt írd át a saját szolgáltatásaidra
- **Backup szkriptek** – útvonalak és konténer nevek a fejlécben konfigurálhatók
- **sys-update.sh** – automatikusan detektálja az OS-t és a csomagkezelőt

## Telepítés

```bash
chmod +x ~/.files/scripts/*.sh
```

Cron példa (root crontab):
```cron
0  3    * * *   /home/brtkcs/.files/scripts/vaultwarden-backup.sh
15 3    * * *   /home/brtkcs/.files/scripts/gitea-backup.sh
30 3    * * *   /home/brtkcs/.files/scripts/immich-backup.sh
0  6    * * *   /home/brtkcs/.files/scripts/docker-cleanup.sh --force
0  7    * * *   /home/brtkcs/.files/scripts/log-summary.sh
0  */4  * * *   /home/brtkcs/.files/scripts/health-check.sh --quiet
```

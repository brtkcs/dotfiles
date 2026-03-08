# Backup szkriptek

Napi automatikus mentés cron-ból. Minden szkript önállóan is működik – ha a `backup-lib.sh` elérhető, azt használja, ha nem, saját fallback függvényeket.

## Felépítés

```
scripts/
├── backup-lib.sh              # Közös függvények (opcionális)
├── vaultwarden-backup.sh      # Vaultwarden mentés
├── gitea-backup.sh            # Gitea mentés (Alpine/sh)
└── immich-backup.sh           # Immich DB dump + upload mentés
```

## backup-lib.sh – közös könyvtár

Amit biztosít:
- **`acquire_lock "név"`** – megakadályozza hogy két backup egyszerre fusson (PID alapú lock)
- **`setup_error_trap "név"`** – hibánál `/tmp/backup-NÉV.status` fájlba ír státuszt
- **`cleanup_old_dirs "mappa" napok`** – dátumozott mappák törlése retention alapján
- **`cleanup_old_files "mappa" "prefix" "suffix" napok`** – dátumozott fájlok törlése
- **`report_size "útvonal" "címke"`** – backup méret kiírása
- **`blog/blog_ok/blog_warn/blog_err`** – egységes logolás Werkstatt palettával

## Szkriptek

### vaultwarden-backup.sh
1. Konténer leállítása (`docker stop`)
2. Rsync másolás dátumozott mappába
3. Konténer újraindítása
4. Retention törlés

### gitea-backup.sh
1. Szolgáltatás leállítása (`rc-service stop`)
2. Rsync másolás dátumozott mappába
3. Szolgáltatás újraindítása
4. Retention törlés

### immich-backup.sh
1. PostgreSQL dump (gzip tömörítéssel, nem kell leállítani)
2. Upload mappa rsync (`--link-dest` = csak a változások foglalnak helyet)
3. Retention törlés (DB dumpok + upload mappák külön)

## Konfiguráció

Minden szkript fejlécében a saját beállításai:

```bash
SOURCE="/srv/vault/vw-data/"   # mit mentünk
BACKUP_DIR="/mnt/bak/vaultwarden"  # hova mentünk
CONTAINER="vaultwarden"        # konténer/szolgáltatás neve
KEEP_DAYS=7                    # retention napokban
LOG="/var/log/vaultwarden-backup.log"
```

## Cron beállítás

```cron
# root crontab: sudo crontab -e
0  3    * * *   /home/brtkcs/.files/scripts/vaultwarden-backup.sh
15 3    * * *   /home/brtkcs/.files/scripts/gitea-backup.sh
30 3    * * *   /home/brtkcs/.files/scripts/immich-backup.sh
```

## Biztonság

- **Lock fájl**: `/tmp/NÉV-backup.lock` – PID-t tárol, ellenőrzi hogy a process még él-e
- **Státusz fájl**: `/tmp/backup-NÉV.status` – `OK` vagy `FAILED` + időbélyeg
- **Hiba trap**: ha bármi hiba történik (`set -e`), a státusz fájl FAILED-et kap

## Monitoring integráció

A státusz fájlok a `health-check.sh` vagy `log-summary.sh` által olvashatók:

```bash
# Gyors ellenőrzés
cat /tmp/backup-vaultwarden.status
cat /tmp/backup-gitea.status
cat /tmp/backup-immich.status
```

## Önálló működés

Ha a `backup-lib.sh` nem elérhető (pl. másik szerveren futtatod a szkriptet), minden backup szkript tartalmaz fallback függvényeket – ugyanazt a funkcionalitást biztosítják, csak a lib szép wrapper nélkül.

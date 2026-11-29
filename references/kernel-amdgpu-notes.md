# Notes noyau — `amdgpu` et la Radeon HD 7750

## Paramètres utiles

| Paramètre | Valeur actuelle | Effet |
|---|---|---|
| `amdgpu.dc` | `-1` (défaut) | Active Display Core ; `0` désactive (peut supprimer le 4K) |
| `amdgpu.dpm` | `-1` (défaut) | Gestion dynamique de puissance |
| `amdgpu.ppfeaturemask` | défaut | Débloque les niveaux de puissance avancés (risqué) |
| `amdgpu.gpu_recovery` | `0` | `1` tente un reset au lieu de bloquer |

Vérification : `for p in dc dpm pm; do cat /sys/module/amdgpu/parameters/$p; done`

## En cas de `ring gfx timeout`

1. Le noyau tente un reset du GPU ; regarder `journalctl -k -b | grep -i amdgpu`.
2. Si Mesa appelle `abort()`, Xorg meurt (SIGABRT) et SDDM réaffiche le greeter.
3. Vérifier que ce n'est pas un redémarrage : `cat /proc/sys/kernel/random/boot_id`
   ne change pas.
4. Redémarrer le compositeur avant de relancer une session :
   `systemctl --user restart plasma-kwin_x11.service` (SIGKILL si bloqué).

## Fichiers

- `/sys/class/drm/card1/device/pp_dpm_sclk` — niveaux de fréquence GPU.
- `/sys/class/drm/card1/device/hwmon/hwmon5/temp1_input` — température (millidegrés).
- `/sys/kernel/debug/dri/1/` — debugfs (root), utile pour `amdgpu_gem_info`.

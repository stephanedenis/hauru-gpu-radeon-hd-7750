# GPU affichage — AMD Radeon HD 7750 (Cape Verde PRO)

> **En une phrase.** La seule carte qui pilote les écrans : une Radeon HD 7750 fanless ou silencieuse, trois sorties actives, `amdgpu` et une configuration X qui exclut volontairement les Quadro.

**Fiche autonome** : tout ce qui est nécessaire pour identifier, diagnostiquer, remplacer et remettre en service ce composant de **Hauru** sans Internet. Dernière vérification : **2026-11-29** — openSUSE Tumbleweed (snapshot 20260919), noyau `7.2.6-1-default`.

> ⚠️ C'est une carte **ancienne (2012)** dont le pilote Mesa peut tuer Xorg sur un `ring gfx timeout` : un écran qui revient au greeter ressemble à un redémarrage, mais le `Boot ID` ne change pas.
>
> ⚠️ Ne jamais activer `amdgpu.dc=0` sans redémarrage de secours prévu : cela peut supprimer le 4K et les sorties DisplayPort.

## 1. Identité

| Champ | Valeur |
|---|---|
| **Carte** | AMD Radeon HD 7750 (Cape Verde PRO), PCI `1002:683f` |
| **Sous-système** | Hightech Information System (HIS), device `3500` |
| **Bus** | `a1:00.0`, NUMA 1 (CPU 2), sorties `card1-DP-1` à `DP-6` |
| **Pilote** | `amdgpu` (KMS), firmware `amdgpu/cape_verde_*.bin` |
| **Mémoire** | 1 Go GDDR5, bus 128 bits |
| **Sorties** | 2× mini-DP, 1× HDMI, 1× DVI (modèle HIS) ; 3 sorties actives |
| **Écrans** | DP-3 = Dell S3221QS 4K ; DP-2 = Dell E176FP ; DP-5 = E180HV |
| **Alimentation** | 55 W, alimentée par le slot PCIe (pas de connecteur auxiliaire) |
| **Température** | ~40–60 °C selon charge ; ventilateur nettoyé le 31/10/2026 |
| **Configuration X** | `modesetting` + `amdgpu`, `SWcursor on`, `AutoAddGPU off` |

## 2. Rôle et emplacement dans la machine

La Radeon est le **GPU d'affichage exclusif**. Elle rend le bureau Plasma, les trois moniteurs et les applications graphiques. Les deux Quadro restent invisibles pour X : c'est le choix qui a stabilisé la machine après les conflits de pilotes.

Elle est sur le **CPU 2 (NUMA 1)**, comme la grappe NVMe. Un rendu ou un calcul OpenGL qui parle beaucoup à la carte a donc intérêt à être placé sur le nœud 1 ; à l'inverse, un transfert depuis un disque du nœud 0 traverse le QPI.

### Emplacement

Carte fille dans un slot PCIe du CPU 2, en bas de la tour. Les trois câbles DisplayPort partent de l'arrière ; l'E176FP et l'E180HV passent probablement par des adaptateurs DP→VGA, à confirmer visuellement.

La carte ne porte pas de connecteur d'alimentation PCIe. Son ventilateur est le seul élément mobile ; il a été dégagé le 31/10/2026 (61–69 °C à 42 % de PWM au repos, contre 79–81 °C à 59 % avant).

## 3. Caractéristiques techniques

| Caractéristique | Valeur |
|---|---|
| **Architecture** | Cape Verde PRO, 28 nm, GCN 1.0 |
| **Stream processors** | 512 |
| **Texture / ROP** | 32 TMU / 16 ROP |
| **Fréquence** | 900 MHz (fiche AMD) ; 1125 MHz pour la GDDR5 (4,5 Gbps) |
| **Mémoire** | 1 Go GDDR5, 128 bits, 72 Go/s (4,5 Gbps) |
| **API** | DirectX 11.1, OpenGL 4.5, Vulkan 1.0 (Mesa RADV) |
| **Décodage vidéo** | UVD 3 (H.264, VC-1, MPEG-2) ; pas d'AV1 |
| **Sorties max** | 3 écrans simultanés sans MST ; 4 avec DisplayPort MST |
| **Consommation** | **55 W indicatifs** (non documentés par AMD) ; alimentation recommandée 400 W |
| **PCIe** | Gen3 ×16 (négocié 8 GT/s ×16) |

## 4. Pilotes, firmware et configuration

| Élément | Valeur |
|---|---|
| **Noyau** | `amdgpu`, `radeon` noirlisté de fait (amdgpu prend la carte) |
| **Firmware** | `/lib/firmware/amdgpu/cape_verde_*.bin` |
| **Mesa** | `libgallium`, backend `radeonsi` ; `vblank_mode=0` encore exporté |
| **Xorg** | `/etc/X11/xorg.conf.d/20-bureau-amd.conf` |
| **Compositeur** | KWin X11, OpenGL `gl2` |
| **Paramètres noyau** | `amdgpu.dc=-1` (défaut), pas de `amdgpu.dpm=` |
| **Diagnostic** | `xrandr`, `kscreen-doctor`, `journalctl -k`, `sensors` |

```text
# /etc/X11/xorg.conf.d/20-bureau-amd.conf
Section "Device"
    Identifier "Radeon"
    Driver "amdgpu"
    Option "SWcursor" "on"
EndSection
```

`AutoAddGPU off` empêche X d'ajouter les Quadro. `vblank_mode=0` est exporté dans `~/.config/plasma-workspace/env/50-clients-qt-sans-opengl.sh` ; c'est une béquille du 13/10, jamais retirée.

## 5. Diagnostic

Les commandes `xrandr` ont besoin de `DISPLAY` et `XAUTHORITY`. Le script `scripts/01-identifier.sh` les retrouve depuis `plasmashell`.

Le script [`scripts/01-identifier.sh`](scripts/01-identifier.sh) rejoue l'identification ; [`scripts/02-sante.sh`](scripts/02-sante.sh) contrôle la santé. Les deux sont en **lecture seule**.

**Carte et pilote**

```bash
lspci -nn -s a1:00.0; lspci -k -s a1:00.0
```

**Sorties**

```bash
for c in /sys/class/drm/card1-DP-*; do echo "$(basename $c) $(cat $c/status) $(cat $c/enabled)"; done
```

**Modes X**

```bash
xrandr --query
```

**Paramètres amdgpu**

```bash
for p in dc dpm pm; do echo "$p=$(cat /sys/module/amdgpu/parameters/$p 2>/dev/null)"; done
```

**Firmware**

```bash
ls -l /lib/firmware/amdgpu/cape_verde_* 2>/dev/null
```

**Température et fréquence**

```bash
cat /sys/class/drm/card1/device/hwmon/hwmon*/temp1_input 2>/dev/null; cat /sys/class/drm/card1/device/pp_dpm_sclk 2>/dev/null
```

**Erreurs noyau**

```bash
journalctl -k -b 2>/dev/null | grep -iE 'amdgpu|ring gfx|flip_done|drm' | tail -40 || true
```

## 6. Pannes connues et remèdes

**Trois `ring gfx timeout` en 21 h (30–31/10/2026)** — 30/10 14:40 (Xorg), 30/10 22:02 (KWin), 31/10 11:26 (KWin). Le reset noyau réussit, mais Mesa (`libgallium`) appelle `abort()` et tue Xorg. SDDM réaffiche le greeter ; le `Boot ID` ne change pas. Chantiers : `2026-10-30-radeon-blocage-gpu-xorg/`, `2026-10-31-radeon-blocage-gpu-recidive/`.

**Perte de contexte OpenGL** — `Could not delete framebuffer because no context is current`, précédé de `Failed to set CTM property: -13`. Remède : `systemctl --user restart plasma-kwin_x11.service` (SIGKILL si nécessaire).

**Flap DisplayPort** — DP-4 a flappé 13 fois en 17 s le 31/10. Un seul flap déclenche KScreen sur tout le layout. Le câble/connecteur est le suspect ; DP-4 est aujourd'hui inutilisé.

**4K à 60 Hz = charge maximale** — la Radeon n'a que 8 CU et pas de décodage moderne. Pour un test de stabilité, passer DP-3 en 3840×2160 @ 30 Hz ou débrancher DP-2/DP-5.

**Pose de mode qui bloque** — `xrandr --mode` sur l'E176FP peut prendre des dizaines de secondes sans geler X ; vérifier depuis un autre shell.

**Ventilateur encrassé** — le nettoyage du 31/10 a fait passer le repos de 79–81 °C à 61–69 °C. À refaire tous les 6–12 mois.

**`amdgpu.dc=0` non testé** — piste documentée mais non validée ; elle peut supprimer le 4K. Ne pas l'appliquer sans mesure.

## 7. Remplacer ou remettre en service

1. Hors tension, débrancher les trois câbles DisplayPort, déverrouiller le loquet du slot, retirer la carte.
2. Remonter une carte de même gabarit : le refroidissement du 7910 est conçu pour une carte simple largeur à cet emplacement.
3. Au démarrage, vérifier `lspci -nn -s a1:00.0`, `card1` dans `/sys/class/drm/`, puis `xrandr --query`.
4. Si X ne démarre pas : vérifier que `20-bureau-amd.conf` n'a pas été modifié et que le module `amdgpu` se charge (`dmesg | grep amdgpu`).
5. Un remplacement par une carte plus récente (RDNA) est possible mais impose de vérifier la alimentation, la longueur et le support de `amdgpu` ; garder la Radeon comme référence de secours.

## 8. Références hors-ligne

Les fichiers listés ci-dessous sont versionnés dans [`references/`](references/). Les URL et empreintes sont dans [`references/SOURCES.md`](references/SOURCES.md).

| Référence | Usage | Fichier local |
|---|---|---|
| Spécifications AMD Radeon HD 7750 | sorties, fréquences, TDP | `amd-radeon-hd-7750-specs.pdf` |
| Notes noyau amdgpu | paramètres, reset, journal | `kernel-amdgpu-notes.md` |
| Chantier Radeon 7750 du dépôt parent | topologie, DPM, vblank | `lien-equipment-hauru-radeon.md` |
| Chantier blocage GPU 30–31/10 | coredumps, pistes | `lien-equipment-hauru-blocage.md` |

## 9. Journal des interventions

## 2026-11-29 — création de la fiche

- `card1` = Radeon, `amdgpu` chargé, trois sorties actives.
- Aucun `ring gfx timeout` dans le boot courant (à vérifier par le script de santé).
- DP-4 déconnecté depuis le flap du 31/10.


---

## 10. Naviguer dans le corpus

| Document | Contenu |
|---|---|
| [`equipment-hauru/hardware/README.md`](https://github.com/stephanedenis/equipment-hauru/blob/main/hardware/README.md) | index des cartes, topologie et schéma de bus |
| [`equipment-hauru/docs/AUTONOMIE-HORS-LIGNE.md`](https://github.com/stephanedenis/equipment-hauru/blob/main/docs/AUTONOMIE-HORS-LIGNE.md) | fonctionnement prolongé sans Internet, sauvegardes, vérifications |
| [`equipment-hauru/AGENTS.md`](https://github.com/stephanedenis/equipment-hauru/blob/main/AGENTS.md) | état de la machine et pièges connus |

> **Cette fiche est autonome.** Les manuels constructeur sont dans
> [`references/`](references/) avec leurs empreintes SHA-256 : si un lien
> externe meurt, la copie locale reste la source de vérité.

*Fiche générée le 2026-11-29 — toute modification manuelle doit être reportée dans
le générateur `scripts/hardware/cartes/` du dépôt parent.*

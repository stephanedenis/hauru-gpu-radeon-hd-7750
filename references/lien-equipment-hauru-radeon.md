# Chantier Radeon HD 7750 — dépôt `equipment-hauru`

Source : `system/migrations-2026/2026-10-25-radeon-7750-affichage/`
<https://github.com/stephanedenis/equipment-hauru/tree/main/system/migrations-2026/2026-10-25-radeon-7750-affichage>

## Ce qu'il faut retenir

- `amdgpu.dc` vaut `-1` (défaut) : le 4K a été obtenu par **recâblage**, pas par
  un paramètre noyau.
- `vblank_mode=0` est encore exporté dans
  `~/.config/plasma-workspace/env/50-clients-qt-sans-opengl.sh`.
- La topologie actuelle (DP-3 4K, DP-2 E176FP, DP-5 E180HV) date du 28/10/2026.

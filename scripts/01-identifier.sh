#!/usr/bin/env bash
# GPU affichage — AMD Radeon HD 7750 (Cape Verde PRO)
#
# But         : identifier le composant et son état.
# Effets      : aucun (sortie standard uniquement).
# Mode d'emploi : scripts/01-identifier.sh
#
# Ce script est en lecture seule : il n'écrit ni ne modifie rien sur le
# système. Il peut être rejoué hors ligne, sans root, sauf mention
# explicite d'une commande privilégiée.


set -euo pipefail

HOTE="$(hostname)"
echo "=== ${HOTE} — GPU affichage — AMD Radeon HD 7750 (Cape Verde PRO) ==="
echo "Date : $(date -Is)"
echo "Noyau: $(uname -r)"
echo
echo "--- Carte et pilote ---"
(
  lspci -nn -s a1:00.0; lspci -k -s a1:00.0
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Sorties ---"
(
  for c in /sys/class/drm/card1-DP-*; do echo "$(basename $c) $(cat $c/status) $(cat $c/enabled)"; done
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Modes X ---"
(
  xrandr --query
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Paramètres amdgpu ---"
(
  for p in dc dpm pm; do echo "$p=$(cat /sys/module/amdgpu/parameters/$p 2>/dev/null)"; done
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Firmware ---"
(
  ls -l /lib/firmware/amdgpu/cape_verde_* 2>/dev/null
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Température et fréquence ---"
(
  cat /sys/class/drm/card1/device/hwmon/hwmon*/temp1_input 2>/dev/null; cat /sys/class/drm/card1/device/pp_dpm_sclk 2>/dev/null
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "--- Erreurs noyau ---"
(
  journalctl -k -b 2>/dev/null | grep -iE 'amdgpu|ring gfx|flip_done|drm' | tail -40 || true
) 2>&1 || echo "(commande indisponible ou périphérique absent)"
echo
echo "=== fin ==="

#!/usr/bin/env bash
# GPU affichage — AMD Radeon HD 7750 (Cape Verde PRO)
#
# But         : contrôler la santé du composant.
# Effets      : aucun (sortie standard uniquement).
# Mode d'emploi : scripts/02-sante.sh
#
# Ce script est en lecture seule : il n'écrit ni ne modifie rien sur le
# système. Il peut être rejoué hors ligne, sans root, sauf mention
# explicite d'une commande privilégiée.


set -euo pipefail

HOTE="$(hostname)"
echo "=== Santé — GPU affichage — AMD Radeon HD 7750 (Cape Verde PRO) ==="
echo "Date : $(date -Is)"
echo
echo "--- Erreurs GPU cumulées ---"
(
  journalctl -k -b 2>/dev/null | grep -cE 'ring gfx timeout|GPU reset|flip_done timed out' || true
) 2>&1 || echo "(mesure indisponible)"
echo
echo "--- Température ---"
(
  cat /sys/class/drm/card1/device/hwmon/hwmon*/temp1_input 2>/dev/null
) 2>&1 || echo "(mesure indisponible)"
echo
echo "--- Ventilateur ---"
(
  cat /sys/class/drm/card1/device/hwmon/hwmon*/pwm1 2>/dev/null; cat /sys/class/drm/card1/device/hwmon/hwmon*/fan1_input 2>/dev/null
) 2>&1 || echo "(mesure indisponible)"
echo
echo "--- Contexte OpenGL KWin ---"
(
  journalctl --user -b 2>/dev/null | grep -c 'Could not delete framebuffer' || true
) 2>&1 || echo "(mesure indisponible)"
echo
echo "--- Charge des liens ---"
(
  grep -E 'amdgpu' /proc/interrupts | head
) 2>&1 || echo "(mesure indisponible)"
echo
echo "=== fin ==="

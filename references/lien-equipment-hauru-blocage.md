# Blocages GPU 30–31/10/2026 — dépôt `equipment-hauru`

Sources :
- `system/migrations-2026/2026-10-30-radeon-blocage-gpu-xorg/`
- `system/migrations-2026/2026-10-31-radeon-blocage-gpu-recidive/`

## Ce qu'il faut retenir

- Trois `ring gfx timeout` en 21 h ; à chaque fois Mesa (`libgallium`) appelle
  `abort()` et tue Xorg (SIGABRT). SDDM réaffiche le greeter : cela **ressemble**
  à un redémarrage alors que le `Boot ID` ne change pas.
- Pistes : 4K@30, `amdgpu.dc=0` (non testé), bascule des écrans sur une RTX 5000.
- Ventilateur nettoyé le 31/10 : 61–69 °C à 42 % de PWM au repos.

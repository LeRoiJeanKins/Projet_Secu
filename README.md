# CTF d'examen « Opération SocialBox » — Juice Shop (TP4 + TP5)

CTF d'examen (2 h, sans internet). Point de départ : le faux réseau social **SocialBox**
(profil fictif de Paul Michel) → recon OSINT → attaque de la boutique **Juice Shop**.
Format capture-the-flag : on collecte des drapeaux, pas de points par question, pas de QCM.
Techniques mobilisées :
- **TP1 — OSINT** (Recherche d'informations)
- **TP4 — Injection** (SQLi login bypass, UNION, XSS, crack MD5)
- **TP5 — Contrôle d'accès** (IDOR, brute force admin, mass assignment, logique métier, JWT)

## Contenu
```
juice-shop-exam/
├─ docker-compose.yml     # Juice Shop (127.0.0.1:3001) + profil SocialBox (127.0.0.1:8080)
├─ profil/index.html      # faux réseau social SocialBox (Paul Michel) + 2 drapeaux cachés
├─ pare-feu/allowlist.nft # politique "tout bloqué sauf allowlist" de la VM d'examen
├─ enonce-exam.md         # sujet CTF distribué aux étudiants
└─ corrige-exam.md        # corrigé correcteur (drapeaux + solutions) — NE PAS distribuer
```

## Lancer
```bash
docker compose pull          # une seule fois, AVANT l'examen (la VM sera coupée d'internet)
docker compose up -d
# ouvrir http://127.0.0.1:3001  (Juice Shop)  et  http://127.0.0.1:8080  (profil)
```

## Mode de l'application (la différence entre les 2 TP)
- `ctf` (défaut) : affiche les flag codes → pratique pour corriger.
- `unsafe` : tous les défis actifs, sans flag.
```bash
JUICE_MODE=unsafe docker compose up -d   # pour reproduire le réglage du TP4
```

## À faire avant de distribuer
- **Ne pas toucher** aux drapeaux `FLAG{...}` cachés dans `profil/index.html` : ils sont
  volontaires (cible OSINT). Les solutions sont dans `corrige-exam.md`, pas dans la page.
- Épingler une version précise de l'image (`bkimminich/juice-shop:vXX`) une fois tirée.
- Pré-tirer les images et les figer dans la VM d'examen.

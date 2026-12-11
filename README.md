# Environnement d'examen — Juice Shop (TP4 + TP5)

Projet d'examen (2 h, sans internet) couvrant **deux TP** sur OWASP Juice Shop :
- **TP4 — Injection** (SQLi login bypass, UNION, XSS, bonus hash MD5)
- **TP5 — Contrôle d'accès** (IDOR, brute force admin, mass assignment, logique métier, JWT)

## Contenu
```
juice-shop-exam/
├─ docker-compose.yml     # Juice Shop (127.0.0.1:3001) + profil SocialBox (127.0.0.1:8080)
├─ profil/index.html      # faux réseau social (persona fictif "Paul Michel", amorce OSINT / TP1)
├─ pare-feu/allowlist.nft # politique "tout bloqué sauf allowlist" de la VM d'examen
├─ enonce-exam.md         # sujet distribué aux étudiants (/20 + bonus)
└─ corrige-exam.md        # corrigé correcteur — NE PAS distribuer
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
- Retirer le bloc de commentaire « secrets semés » en tête de `profil/index.html`.
- Épingler une version précise de l'image (`bkimminich/juice-shop:vXX`) une fois tirée.
- Pré-tirer les images et les figer dans la VM d'examen.

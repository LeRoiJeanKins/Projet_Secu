# CTF d'examen "Operation SocialBox" - Juice Shop (TP4 + TP5)

CTF d'examen (2 h, sans internet). Point de depart : le faux reseau social **SocialBox**
(profil fictif de Paul Michel) -> recon OSINT -> acces a son compte dans la boutique
**Juice Shop** -> elevation et exploitation. Format capture-the-flag : on collecte des
drapeaux, pas de points par question, pas de QCM.

Techniques mobilisees :
- **TP4 - Injection** (SQLi login bypass, UNION, XSS, crack MD5)
- **TP5 - Controle d'acces** (IDOR, brute force admin, mass assignment, logique metier, JWT)

## Contenu
```
juice-shop-exam/
├─ docker-compose.yml     # Juice Shop (127.0.0.1:3001) + profil SocialBox (127.0.0.1:8080)
├─ setup-paul-seed.sh     # cree le fichier de seed avec le compte "Paul Michel"
├─ juice-shop-data/       # genere par le script : users.yml (comptes defaut + Paul)
├─ profil/index.html      # faux reseau social SocialBox + 2 drapeaux dissimules
├─ pare-feu/allowlist.nft # politique "tout bloque sauf allowlist" de la VM d'examen
├─ enonce-exam.md         # sujet CTF distribue aux etudiants (+ aide-memoire)
└─ corrige-exam.md        # corrige correcteur - NE PAS distribuer
```

## Mise en place (dans l'ordre)
```bash
docker compose pull          # une seule fois, AVANT l'examen (la VM sera coupee d'internet)
./setup-paul-seed.sh         # genere juice-shop-data/users.yml (comptes par defaut + Paul)
docker compose up -d
# ouvrir http://127.0.0.1:3001  (Juice Shop)  et  http://127.0.0.1:8080  (profil)
```

Le compte **paul.michel@juice-sh.op / Caramel1998** est alors seede a chaque demarrage
(ses identifiants se reconstituent via l'OSINT sur SocialBox). Comme `juice-shop-data/`
fait partie du dossier, le compte est "deja la" sur toute VM qui recoit le projet.

## Mode de l'application (la difference entre les 2 TP)
- `ctf` (defaut) : affiche les flag codes -> pratique pour corriger.
- `unsafe` : tous les defis actifs, sans flag.
```bash
JUICE_MODE=unsafe docker compose up -d   # pour reproduire le reglage du TP4
```

## Notes
- Juice Shop reinitialise sa base a chaque demarrage : le seed (users.yml) recree Paul
  automatiquement a chaque `up`. Rien a relancer a la main.
- Les drapeaux `FLAG{...}` dans `profil/index.html` sont volontaires (cible OSINT) : ne
  pas les retirer. Les solutions sont dans `corrige-exam.md`.
- Pare-feu : appliquer `pare-feu/allowlist.nft` seulement APRES avoir tire les images
  (il bloque tout le trafic sortant par defaut).

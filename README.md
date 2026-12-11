# CTF d'examen "Operation SocialBox" - Juice Shop (TP4 + TP5)

CTF d'examen (2 h, sans internet). Point de depart : le faux reseau social **SocialBox**
(profil fictif de Paul Michel) -> recon OSINT -> acces a son compte dans la boutique
**Juice Shop** -> elevation et exploitation. Format capture-the-flag : on collecte des
drapeaux, pas de points par question, pas de QCM.

Techniques mobilisees :
- **TP4 - Injection** (SQLi login bypass, XSS via l'API produit)
- **TP5 - Controle d'acces** (brute force admin, mass assignment, logique metier / prix et total negatifs)

## Contenu
```
juice-shop-exam/
├─ docker-compose.yml       # Juice Shop (127.0.0.1:3001) + SocialBox (127.0.0.1:8080) + seed-paul
├─ juice-shop-config/
│  └─ exam.yml              # personnalisation de la boutique (nom, theme, flags)
├─ profil/index.html        # faux reseau social SocialBox + 2 drapeaux dissimules
├─ pare-feu/allowlist.nft   # politique "tout bloque sauf allowlist" de la VM d'examen
├─ enonce-exam.md           # sujet CTF distribue aux etudiants (+ aide-memoire)
└─ corrige-exam.md          # corrige correcteur - NE PAS distribuer
```

## Mise en place
```bash
docker compose pull          # une seule fois, AVANT l'examen (la VM sera coupee d'internet)
docker compose up -d
# ouvrir http://127.0.0.1:3001  (Juice Shop)  et  http://127.0.0.1:8080  (profil)
```

Le compte **paul.michel@juice-sh.op / Caramel1998** est cree automatiquement au demarrage
par le service `seed-paul` (il attend que Juice Shop reponde, puis l'inscrit via l'API).
Ses identifiants se reconstituent via l'OSINT sur SocialBox. Rien a lancer a la main.

## Personnalisation de la boutique (pour ne pas "reprendre" le site du TP)
- La boutique est rebrandee via `juice-shop-config/exam.yml` (charge par `NODE_ENV=exam`) :
  nom, thème couleur, flag codes affiches. Change le nom et le thème dans ce fichier.
  Valeurs de thème valides : deeppurple-amber, indigo-pink, pink-bluegrey, purple-green,
  blue-lightblue, bluegrey-lightgreen, deeporange-indigo, lime-green, neon-fire.
- Logo custom (optionnel) : deposer l'image dans les assets du conteneur et pointer
  `application.logo` dessus (demande un montage supplementaire - a faire a la demande).
- Ajouter des produits : Juice Shop exige certains produits "speciaux" pour demarrer, donc
  on ne remplace pas la liste, on y AJOUTE. Fournis la liste des produits voulus
  (nom, prix, description) et on genere la config complete.
- Attention : sous le capot ca reste Juice Shop (domaine `juice-sh.op`, memes failles).

## Modes
- `exam` (defaut) : boutique personnalisee + flag codes.
- `unsafe` : defis actifs sans flag ni personnalisation (reglage du TP4).
```bash
JUICE_MODE=unsafe docker compose up -d
```

## Notes
- Juice Shop reinitialise sa base a chaque demarrage. Le service `seed-paul` recree Paul
  a chaque `docker compose up`. Si tu ne recrees QUE juice-shop (ex.
  `docker compose up -d --force-recreate juice-shop`), relance aussi l'amorceur :
  `docker compose up -d --force-recreate seed-paul`. Le plus simple reste `down` puis `up`.
- Verifier que Paul est bien cree : `docker compose logs seed-paul` doit finir par "termine".
- Les drapeaux `FLAG{...}` dans `profil/index.html` sont volontaires (cible OSINT) : ne
  pas les retirer. Les solutions sont dans `corrige-exam.md`.
- Pare-feu : appliquer `pare-feu/allowlist.nft` seulement APRES avoir tire les images
  (il bloque tout le trafic sortant par defaut). L'amorceur passe par le reseau interne
  Docker, il n'est donc pas gene par l'allowlist.

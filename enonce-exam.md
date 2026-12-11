# CTF d'examen - Operation "SocialBox"

**Duree indicative : 2 h - sans acces internet - tout est isole dans la VM**

Paul Michel est community manager chez Juice Shop, et il laisse trainer trop
d'informations en ligne. Partez de son profil public, reconstituez de quoi entrer dans
son compte, puis prenez la main sur la boutique. Capturez un maximum de drapeaux.

> Cadre legal. Techniques autorisees uniquement sur les applications fournies, dans
> votre VM. Les rejouer ailleurs est une infraction penale (art. 550bis, 314bis,
> 550ter). Ici, tout est fictif et a vous.

## Regle du jeu

- Deux formats de drapeau :
  - `FLAG{...}` : dissimules dans le faux site **SocialBox** (`http://127.0.0.1:8080`).
  - flag code : affiches par **Juice Shop** (`http://127.0.0.1:3001`), aussi listes
    dans le Score Board (`/#/score-board`).
- Rendu : la liste des drapeaux captures, avec une capture d'ecran comme preuve.
- Pas de points par question : c'est le nombre de drapeaux qui compte.
- Plusieurs objectifs ont plusieurs chemins possibles : a vous de choisir.

## Demarrage

```bash
docker compose up -d
```
Cibles : `http://127.0.0.1:8080` (SocialBox) et `http://127.0.0.1:3001` (Juice Shop).

---

## Niveau 1 - Reconnaissance (SocialBox)

Le profil de Paul est bavard, mais tout n'est pas visible a l'ecran, et rien ne vous
sera servi tout cru.

- Trouvez les deux drapeaux dissimules dans le profil : l'un dans le code de la page
  (il n'est pas en clair), l'autre dans un contenu qui n'est pas affiche.
- Reconstituez l'**adresse e-mail professionnelle** de Paul (la boutique a une
  convention d'adresses : trouvez-la, puis appliquez-la a Paul).
- Reconstituez son **mot de passe**. Il ne l'ecrit nulle part, mais il en dit trop sur
  ses habitudes et sur lui-meme. Croisez ce qu'il laisse paraitre.

## Niveau 2 - Acces initial (Juice Shop)

- Avec ce que vous avez reconstitue au Niveau 1, connectez-vous au compte de Paul Michel
  sur la boutique.
- Une fois dans son compte, retrouvez l'**adresse postale** qu'il y a enregistree
  (c'est l'impact concret de la prise de compte).

## Niveau 3 - Elevation

- Obtenez un acces **administrateur** (par injection sur le formulaire de connexion,
  ou en exploitant un mot de passe faible et l'absence de limite de tentatives).

## Niveau 4 - Base de donnees

- Faites remonter des donnees que la boutique n'affiche pas.
- Retrouvez un mot de passe en clair a partir de son hash.

## Niveau 5 - Controle d'acces

- Accedez au panier d'un autre client.
- Creez-vous un compte administrateur.
- Passez une commande a total negatif.
- Modifiez votre jeton de session pour changer d'identite.

## Niveau 6 - Chez la victime

- Faites executer votre code chez l'administrateur (XSS stockee via un champ enregistre).
- Bonus binome : pilotez le navigateur de la victime (BeEF).

## Niveau 7 - Abus des droits admin (produits)

Ces objectifs supposent un acces administrateur (Niveau 3).

- Creez un **produit piege** dont la fiche execute du code chez **tous** les visiteurs
  qui la consultent (XSS via l'API de creation de produit, sans passer par l'interface).
- Creez un **produit au prix negatif** (l'API ne verifie pas la coherence du prix).

---

## Annexe - Aide-memoire (rien n'est a connaitre par coeur)

Vous pouvez vous y referer librement : l'examen teste ce que vous savez faire, pas la
syntaxe recitee. A vous de choisir les bonnes cibles et valeurs (les `<...>` sont a
completer).

**Outils (Kali) :** Burp Suite (Proxy/Repeater), `ffuf`, `sqlmap`, `john`/`hashcat`,
DevTools du navigateur. Wordlist : `/usr/share/wordlists/rockyou.txt`
(decompresser au besoin : `gunzip -k rockyou.txt.gz`).

**Reperes Juice Shop :** connexion `POST /rest/user/login` - inscription
`POST /api/Users` - panier `POST /api/BasketItems` - pages `/#/score-board`,
`/#/administration`.

| Pour... | Piste |
|---|---|
| Lire une note encodee | reconnaitre du base64 et le decoder (`base64 -d`, ou CyberChef hors ligne) |
| Injection SQL (login) | la saisie du champ email part dans la requete : une condition toujours vraie + un commentaire `--` |
| Nombre de colonnes (UNION) | `... ORDER BY <n>` jusqu'a l'erreur, puis `UNION SELECT ...` |
| Confirmer une SQLi | `sqlmap -u '<url>' -p <parametre>` |
| Brute force connexion | `ffuf -w <wordlist> -X POST -u http://127.0.0.1:3001/rest/user/login -H 'Content-Type: application/json' -d '{"email":"<cible>","password":"FUZZ"}' -mc 200 -fr 'Invalid email or password'` |
| Casser un hash MD5 | `john --format=raw-md5 --wordlist=<wordlist> <fichier_hash>` |
| Panier d'un autre (IDOR) | DevTools -> Session Storage -> valeur `bid` |
| Compte admin fabrique | ajouter un champ `"role":"<...>"` dans le JSON d'inscription |
| Commande a total negatif | intercepter la requete du panier et mettre une quantite `<...>` |
| Forger un JWT | decoder le jeton (base64), modifier l'identite, neutraliser la signature (`alg:none`) - ex. JWT Editor de Burp |
| XSS stockee | placer une charge `<script>...</script>` dans un champ enregistre (ex. email), declenchee cote admin |
| Creer un produit (admin) | `POST /api/Products` avec un jeton admin (JSON : `name`, `price`, `description`) |
| Produit piege (XSS pour tous) | mettre une charge XSS (iframe/javascript) dans le champ `name` du produit, cree via l'API |
| Lire une adresse enregistree | page `/#/address`, ou `GET /api/Addresss` avec le jeton du compte |

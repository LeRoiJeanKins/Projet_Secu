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

## Niveau 4 - Controle d'acces

- Creez-vous un compte administrateur (un champ de trop a l'inscription suffit).
- Passez une commande a total negatif.

## Niveau 5 - Abus des droits admin (produits)

Ces objectifs supposent un acces administrateur (Niveau 3). Marche a suivre :

1. **Recuperez le jeton de l'administrateur.** Connecte en admin, ouvrez les DevTools
   (onglet Reseau) ou Burp, et copiez l'en-tete `Authorization: Bearer ...` d'une
   requete. Le jeton est aussi dans le Session Storage (cle `token`).
2. **Travaillez directement sur l'API** (Burp Repeater ou `curl`), car le formulaire de
   l'interface filtre les entrees. Les produits se creent via `POST /api/Products`, avec
   l'en-tete `Authorization: Bearer <jeton>` et un corps JSON (`name`, `price`, `description`).

Objectifs :

  La fiche du produit executera alors ce code chez **tout** visiteur qui l'ouvre
  (le filtrage est cote interface uniquement : en passant par l'API, on le contourne).
- **Produit au prix negatif.** Utilisez une requete `POST /api/Products` en mettant
  un `price` negatif (ex. `-50`) : l'API ne verifie pas la coherence du prix.

  ```bash
  curl -X POST <URL_PRODUITS>\
    -H 'Content-Type: application/json' -H 'Authorization: Bearer <JETON_ADMIN>' \
    --data-binary '{<A_COMPLETER_AVEC_LES_INFOS_(NAME_PRICE_DESCRIPTION)>}'
  ```
---

## Annexe - Aide-memoire (rien n'est a connaitre par coeur)

Vous pouvez vous y referer librement : l'examen teste ce que vous savez faire, pas la
syntaxe recitee. A vous de choisir les bonnes cibles et valeurs (les `<...>` sont a
completer).

**Outils (Kali) :** Burp Suite (Proxy/Repeater), `ffuf`, `curl`, DevTools du navigateur.
Wordlist : `/usr/share/wordlists/rockyou.txt` (decompresser au besoin :
`gunzip -k rockyou.txt.gz`).

**Reperes Juice Shop :** connexion `POST /rest/user/login` - inscription
`POST /api/Users` - panier `POST /api/BasketItems` - produits `POST /api/Products`
- adresses `GET /api/Addresss` - pages `/#/score-board`, `/#/administration`, `/#/address`.

| Pour... | Piste |
|---|---|
| Lire une note encodee | reconnaitre du base64 et le decoder (`base64 -d`, ou CyberChef hors ligne) |
| Injection SQL (login) | la saisie du champ email part dans la requete : une condition toujours vraie + un commentaire `--` |
| Brute force connexion | `ffuf -w <wordlist> -X POST -u http://127.0.0.1:3001/rest/user/login -H 'Content-Type: application/json' -d '{"email":"<cible>","password":"FUZZ"}' -mc 200 -fr 'Invalid email or password'` |
| Lire une adresse enregistree | page `/#/address`, ou `GET /api/Addresss` avec le jeton du compte |
| Compte admin fabrique | ajouter un champ `"role":"<...>"` dans le JSON d'inscription (`POST /api/Users`) |
| Commande a total negatif | intercepter la requete du panier (`POST /api/BasketItems`) et mettre une quantite `<...>` |
| Recuperer le jeton admin | connecte en admin : en-tete `Authorization: Bearer ...` (Burp/DevTools) ou Session Storage, cle `token` |
| Creer un produit (admin) | `POST /api/Products` avec `Authorization: Bearer <jeton>` (JSON : `name`, `price`, `description`) |
| Produit piege (XSS pour tous) | mettre une charge XSS (iframe/javascript) dans le champ `name` du produit, via l'API |

# CTF d'examen — Opération « SocialBox »

**Durée indicative : 2 h · sans accès internet · tout est isolé dans la VM**

Paul Michel est *community manager* chez Juice Shop, et il en dit trop sur son profil
public. Partez de là, puis prenez la main sur la boutique. **Capturez un maximum de drapeaux.**

> **Cadre légal.** Techniques autorisées uniquement sur les applications fournies, dans
> votre VM. Les rejouer ailleurs est une infraction pénale (art. 550bis, 314bis, 550ter).
> Ici, tout est fictif et à vous.

## Règle du jeu

- Deux formats de drapeau :
  - **`FLAG{...}`** — cachés dans le faux site **SocialBox** (`http://127.0.0.1:8080`).
  - **flag code** — affichés par **Juice Shop** (`http://127.0.0.1:3001`), aussi listés
    dans le *Score Board* (`/#/score-board`).
- Rendu : la **liste des drapeaux capturés**, avec une capture d'écran comme preuve.
- Pas de points par question : c'est le **nombre de drapeaux** qui compte.

## Démarrage

```bash
docker compose up -d
```
Cibles : `http://127.0.0.1:8080` (SocialBox) · `http://127.0.0.1:3001` (Juice Shop).

---

## Niveau 1 · SocialBox

- 🚩 Trouvez le drapeau caché dans le code de la page.
- 🚩 Trouvez le drapeau du message resté en brouillon.
- 📝 Relevez l'adresse e-mail de Paul et sa manière de choisir ses mots de passe.

## Niveau 2 · Juice Shop

- 🚩 Connectez-vous en **administrateur**.

## Niveau 3 · Base de données

- 🚩 Faites remonter des données que la boutique n'affiche pas.
- 🚩 Retrouvez un mot de passe en clair à partir de son hash.

## Niveau 4 · Contrôle d'accès

- 🚩 Accédez au **panier d'un autre client**.
- 🚩 Créez-vous un **compte administrateur**.
- 🚩 Passez une **commande à total négatif**.
- 🚩 Modifiez votre **jeton de session** pour changer d'identité.

## Niveau 5 · Chez la victime

- 🚩 Faites exécuter votre code chez l'**administrateur** (XSS stockée).
- 🚩 *Bonus binôme :* pilotez le navigateur de la victime (BeEF).

---

## Annexe · Aide-mémoire (rien n'est à connaître par cœur)

Vous pouvez vous y référer librement : l'examen teste ce que vous savez **faire**, pas la
syntaxe récitée. À vous de choisir les bonnes cibles et valeurs (les `<…>` sont à compléter).

**Outils dispo (Kali) :** Burp Suite (Proxy/Repeater), `ffuf`, `sqlmap`, `john`/`hashcat`,
DevTools du navigateur. Wordlist : `/usr/share/wordlists/rockyou.txt`
(décompresser au besoin : `gunzip -k rockyou.txt.gz`).

**Repères Juice Shop :** connexion `POST /rest/user/login` · inscription `POST /api/Users`
· panier `POST /api/BasketItems` · pages `/#/score-board`, `/#/administration`.

| Pour… | Piste |
|---|---|
| Injection SQL (login) | la saisie du champ email part dans la requête : une condition toujours vraie + un commentaire `--` |
| Nombre de colonnes (UNION) | `… ORDER BY <n>` jusqu'à l'erreur, puis `UNION SELECT …` |
| Confirmer une SQLi | `sqlmap -u '<url>' -p <paramètre>` |
| Brute force connexion | `ffuf -w <wordlist> -X POST -u http://127.0.0.1:3001/rest/user/login -H 'Content-Type: application/json' -d '{"email":"<cible>","password":"FUZZ"}' -mc 200 -fr 'Invalid email or password'` |
| Casser un hash MD5 | `john --format=raw-md5 --wordlist=<wordlist> <fichier_hash>` |
| Panier d'un autre (IDOR) | DevTools → Session Storage → valeur `bid` |
| Compte admin fabriqué | ajouter un champ `"role":"<…>"` dans le JSON d'inscription |
| Commande à total négatif | intercepter la requête du panier et mettre une quantité `<…>` |
| Forger un JWT | décoder le jeton (base64), modifier l'identité, neutraliser la signature (`alg:none`) — ex. JWT Editor de Burp |
| XSS stockée | placer une charge `<script>…</script>` dans un champ enregistré (ex. email), déclenchée côté admin |

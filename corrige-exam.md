# Corrigé — CTF « Opération SocialBox » (TP4 + TP5)

*Document correcteur — NE PAS distribuer aux étudiants.*

L'esprit : on note **le nombre de drapeaux capturés ET la qualité de l'explication**
(mécanisme + défense côté dev). Pas de barème par question ; un drapeau sans explication
vaut la moitié. Grille indicative : Niveau 1 = mise en jambe, Niveaux 2–4 = cœur,
Niveau 5 = plus difficile / bonus.

## Niveau 1 · Reconnaissance (SocialBox)

- **Drapeau « source »** = `FLAG{0S1NT_V13W_S0URC3}`. Dans un **commentaire HTML** en
  haut du `<body>` (clic droit → « Afficher la source », ou DevTools). Leçon : ce qui
  part dans le navigateur est lisible par tous ; rien de sensible dans le code client.
- **Drapeau « brouillon »** = `FLAG{BR0U1LL0N_0UBL13}`. Dans un bloc `.card` en
  `style="display:none"` (`id="brouillon-4471"`), visible via DevTools / recherche de
  « FLAG » dans la source. Cacher ≠ protéger (*security by obscurity*).
- **Renseignements à reconstituer :**
  - Convention d'e-mail : `prénom.nom@juice-sh.op` (visible sur le profil :
    `paul.michel@juice-sh.op`). → l'admin se devine : `admin@juice-sh.op`.
  - Recette de mot de passe (brouillon) : *nom du premier chien + année de naissance*.
    Les posts visibles donnent **Caramel** (chien) et **1998** (post « 26 ans » + « 14 mars »)
    → mot de passe type **`Caramel1998`**. C'est le *modus operandi* à exploiter au Niveau 2
    (habitude de mots de passe faibles/réutilisés).

## Niveau 2 · Entrée dans la boutique

Deux chemins acceptés (flag code « Login Admin ») :

- **SQLi login bypass.** Email = `' OR 1=1--` (ou visant le 1er compte, l'admin). La saisie
  est concaténée dans la requête → condition toujours vraie, mot de passe ignoré.
  *Défense :* requête paramétrée + compte BDD à droits minimaux.
- **Brute force.** Cible `admin@juice-sh.op`, mot de passe faible, aucun rate limiting :
  ```bash
  ffuf -w /usr/share/wordlists/rockyou.txt -X POST \
    -u http://127.0.0.1:3001/rest/user/login \
    -H 'Content-Type: application/json' \
    -d '{"email":"admin@juice-sh.op","password":"FUZZ"}' \
    -mc 200 -fr 'Invalid email or password'
  ```
  La tentative qui renvoie **200** donne le mot de passe. *Défense :* politique de mot de
  passe, rate limiting, MFA, pas de compte par défaut.

## Niveau 3 · Pillage de la base

- **UNION.** Sur la recherche produit : provoquer une erreur, trouver le nombre de colonnes
  (`ORDER BY` / ajustement du `UNION SELECT`), puis `UNION SELECT` pour exfiltrer (ex. table
  Users). `sqlmap` confirme. *Défense :* requête paramétrée + messages d'erreur avares.
- **Crack MD5.** Les mots de passe Juice Shop sont en **MD5 non salé** → dictionnaire /
  rainbow table en quelques secondes (`john`/`hashcat` + `rockyou`). *Défense :* hash lent
  et salé (bcrypt/argon2), sel unique par compte.

## Niveau 4 · Contrôle d'accès

- **IDOR panier.** DevTools → Session Storage → valeur `bid` ; ±1 → panier d'un autre.
  *Défense :* vérifier côté serveur, à chaque requête, que l'objet appartient à l'utilisateur.
- **Mass assignment.** `POST /api/Users` : ajouter `"role":"admin"` dans le JSON d'inscription.
  *Défense :* liste blanche des champs acceptés ; `role` fixé côté serveur.
- **Total négatif.** `POST /api/BasketItems` intercepté dans Burp → quantité `-100` ;
  commande à total négatif. *Défense :* valider la règle métier côté serveur (quantité > 0,
  total ≥ 0) — A06 Insecure Design.
- **JWT forgé.** Décoder le JWT (base64), changer l'e-mail/identité, `alg:none` pour
  neutraliser la signature. *Défense :* signer et **vérifier** la signature côté serveur,
  rejeter `alg:none`, aucun secret dans le jeton.

## Niveau 5 · XSS stockée (+ BeEF bonus)

- Compte de test dont un champ (ex. e-mail) contient une XSS stockée ; elle se déclenche
  quand l'**admin** ouvre `/#/administration`. Émetteur = l'attaquant ; exécuteur = la
  victime ; lieu = son navigateur ; le stockage touche tous ceux qui consultent la donnée.
  *Défense :* encodage en sortie selon le contexte + CSP + cookies `HttpOnly`.
- **BeEF :** la même XSS charge un *hook* → l'attaquant pilote le navigateur de la victime.
  C'est une expérience : le seul fait que le code s'exécute chez le binôme prouve l'essentiel.

---

### Drapeaux SocialBox (référence)
`FLAG{0S1NT_V13W_S0URC3}` (source) · `FLAG{BR0U1LL0N_0UBL13}` (brouillon caché).
Les autres drapeaux sont les **flag codes** générés par Juice Shop en mode `ctf`.

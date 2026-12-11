# Examen pratique — Audit de la boutique « Juice Shop »

**Durée indicative : 2 h · sans accès internet · tout est isolé dans la VM**

Vous auditez une instance locale d'OWASP Juice Shop. Cet exercice couvre deux TP :
**TP4 (injection : quand une donnée devient une instruction)** et
**TP5 (contrôle d'accès : quand l'application vous croit sur parole)**.

Comme en TP : réussir une attaque n'est que le début. On attend **une preuve**
(capture de la requête/valeur modifiée + résultat) **et une explication**
(mécanisme + défense côté développeur). Les payloads par cœur ne sont pas notés.

> \*\*Rappel légal.\*\* Ces techniques ne sont autorisées que sur l'application fournie,
> dans votre VM. Les rejouer sur un vrai site, un vrai compte ou une vraie personne
> est une infraction pénale (art. 550bis, 314bis, 550ter).

\---

## Environnement fourni (à lire en premier)

**Images Docker / programmes de la VM d'examen**

|Composant|Image / outil|Rôle|
|-|-|-|
|Cible web|`bkimminich/juice-shop`|boutique volontairement vulnérable (`127.0.0.1:3001`)|
|Faux réseau social|`nginx:1.27-alpine`|page statique « SocialBox » (`127.0.0.1:8080`)|
|Proxy d'interception|Burp Suite|intercepter / rejouer les requêtes HTTP|
|Fuzzing / brute force|`ffuf` + wordlist `rockyou`|automatiser les tentatives de connexion|
|Injection SQL|`sqlmap`|confirmer/automatiser une SQLi|
|Crackage de hash|`john` / `hashcat`|retrouver un mot de passe depuis son hash|

**Sites web autorisés à traverser le pare-feu** (tout le reste est bloqué par défaut) :

* `127.0.0.1:3001` — la boutique Juice Shop
* `127.0.0.1:8080` — le profil SocialBox
* *(aucune destination externe : la VM est coupée d'internet)*

**Démarrage :** `docker compose up -d`, puis ouvrez `http://127.0.0.1:3001`.

\---

## Partie 1 — Injection (TP4) 

**Q1.1 — Connexion admin sans mot de passe (SQLi) — /3**
Connectez-vous sur le compte **administrateur** sans connaître son mot de passe.
Fournissez la valeur injectée dans le champ email, la capture Burp de la requête
modifiée et de la réponse, et **expliquez en une phrase** pourquoi l'application a
validé une identité sans mot de passe valide. Donnez la défense côté développeur.

**Q1.2 — Lire plus que ce que la boutique affiche (UNION)** 
À partir de la recherche de produits, déterminez le nombre de colonnes renvoyées,
puis faites remonter une donnée de votre choix via un `UNION`. Indiquez comment
vous avez trouvé le nombre de colonnes, et citez **deux** défenses (une qui corrige
la faille, une qui limite l'impact).

**Q1.3 — Exécuter du code chez un autre utilisateur (XSS)** 
Distinguez, sur un exemple de la boutique, une **XSS reflétée/DOM** (s'exécute dans
votre propre page) d'une **XSS stockée** (s'exécute chez un autre utilisateur).
Dites, pour la stockée : *qui* envoie le code, *qui* l'exécute, *où*, et pourquoi
le stockage change l'ampleur. Donnez la défense (encodage en sortie + un appui :
CSP ou cookie `HttpOnly`).

> \*\*Bonus (+1) — Du hash au mot de passe.\*\* Les mots de passe sont stockés en MD5
> \*\*non salé\*\*. Retrouvez un mot de passe en clair à partir de son hash, dites
> pourquoi c'est rapide, et quelle est la bonne pratique de stockage.

\---

## Partie 2 — Contrôle d'accès (TP5) 

**Q2.1 — Voir le panier d'un autre (IDOR) — /2**
Expliquez comment, en modifiant l'identifiant de panier (`bid`) côté client, on
accède au panier d'un autre utilisateur. Quel contrôle manquait **côté serveur** ?
Comment s'appelle ce type de faille ?

**Q2.2 — Entrer dans le compte admin (mot de passe faible + pas de rate limiting)** 
Décrivez comment automatiser les tentatives de connexion avec `ffuf` et `rockyou`
contre `/rest/user/login`, et comment vous reconnaissez la bonne tentative dans les
réponses. **Deux** fautes se cumulent ici : lesquelles, et leurs défenses ?

**Q2.3 — Se fabriquer un compte admin (mass assignment)** 
À l'inscription (`POST /api/Users`), quel champ ajoutez-vous dans le JSON pour
obtenir les droits d'administration ? Pourquoi le serveur n'aurait **jamais** dû
l'accepter, et quelle est la défense (deux mots-clés attendus) ?

**Q2.4 — Commande à total négatif (logique métier)** 
L'interface interdit une quantité négative, mais l'API `/api/BasketItems`
l'accepte. Pourquoi un simple validateur de type ne suffit-il pas, et que doit
vérifier le serveur ?

**Q2.5 — Jeton de session forgé (JWT)** 
Un JWT n'est que du base64 signé. Quelle manipulation permet de se faire passer
pour un autre utilisateur, et quelles **trois** règles un serveur doit-il appliquer
sur un jeton ?

\---


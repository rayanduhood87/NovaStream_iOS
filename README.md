# NovaStream pour iPhone — 1.0.0

Lecteur IPTV natif iOS indépendant, basé sur **Another IPTV Player, version iOS 2.4.0** (MIT). Ce n'est pas une application officielle d'Another IPTV. Le projet original et son copyright sont conservés dans le fichier LICENSE.

## Ce qui est inclus

- Projet SwiftUI natif (iOS 18 minimum ; cible iPhone/iPad).
- Lecteur KSPlayer et FFmpegKit, import M3U/M3U8 (fichier ou URL) et Xtream Codes.
- TV en direct, films/séries Xtream, catégories, recherche, favoris, historique et reprise.
- Téléchargements hors ligne, Picture-in-Picture, AirPlay, guide TV, audio/sous-titres.
- Nouvelle identité NovaStream : logo, écran d'ajout de source, teinte cyan, nom et identifiant d'application distincts.
- Pas de SDK publicitaire ni de StoreKit/paiement intégré dans le code de l'application. La sollicitation de notation a également été supprimée.
- Compilation automatique d'un IPA iPhone ARM64 avec GitHub Actions (Mac distant).

Les fonctionnalités de lecture sont héritées de la base 2.4.0 ; leur fonctionnement sur ton iPhone et avec tes flux reste à tester. Ce ZIP est le **code source**, pas un IPA compilé.

## 1. Publier le code sur GitHub depuis Windows

### Méthode graphique recommandée

1. Extrais intégralement le fichier ZIP. Ouvre le dossier `NovaStream_iOS`, celui qui contient `apps`, `scripts`, `.github` et ce README.
2. Télécharge [GitHub Desktop](https://desktop.github.com/) et installe-le. Connecte-toi avec ton compte GitHub gratuit (ou [crée un compte](https://github.com/signup)).
3. Dans GitHub Desktop, clique **File > Add local repository...** et sélectionne le dossier extrait.
4. Si GitHub Desktop dit que ce dossier n'est pas un dépôt Git, clique sur le lien **create a repository here instead**, puis crée le dépôt dans ce dossier existant. Ne crée pas un sous-dossier vide. Ne remplace pas le fichier LICENSE ni le README.
5. Contrôle les fichiers dans **Changes** : ils doivent inclure le dossier `.github/workflows`, `apps/ios` et `scripts`. Si des fichiers restent non validés, saisis `Initial NovaStream iOS` et clique **Commit to main**.
6. Clique **Publish repository**, nomme-le `NovaStream-iOS`, puis **décoche Keep this code private** si tu acceptes que ces sources soient publiques. Un dépôt public bénéficie des runners standard gratuits de GitHub Actions. Ne publie jamais tes identifiants IPTV, tes fichiers personnels ou tes identifiants Apple.
7. Clique **Publish repository**, puis **Repository > View on GitHub**.

Si tu ne souhaites pas que le dépôt soit public, laisse-le privé. Dans ce cas, surveille les minutes de compilation macOS incluses dans ton abonnement GitHub ; le quota gratuit est limité.

### Variante Git en ligne de commande (Git for Windows)

Si tu préfères Git Bash, crée d'abord un dépôt vide `NovaStream-iOS` sur GitHub, sans README ni licence (ces fichiers sont déjà fournis). Ouvre Git Bash dans le dossier `NovaStream_iOS` extrait.

```bash
git init -b main
git add .
git commit -m "Initial NovaStream iOS"
git remote add origin https://github.com/TON_IDENTIFIANT/NovaStream-iOS.git
git push -u origin main
```

Remplace `TON_IDENTIFIANT` par ton nom d'utilisateur GitHub. Si Git demande un nom ou un e-mail lors du commit, configure ton identité Git (de préférence l'adresse noreply disponible dans GitHub > Settings > Emails).

## 2. Compiler le fichier IPA gratuitement

1. Sur la page de ton dépôt GitHub, ouvre l'onglet **Actions**.
2. Sélectionne **NovaStream - Build IPA iPhone**. Si la compilation n'a pas démarré automatiquement, clique **Run workflow > Run workflow** sur la branche principale.
3. Attends que le job se termine (la première compilation doit récupérer les bibliothèques Swift et peut prendre plusieurs minutes).
4. Une fois la compilation verte, ouvre son résultat et descends jusqu'à **Artifacts**.
5. Télécharge **NovaStream-iOS-IPA** et extrais le ZIP obtenu. Tu trouveras `NovaStream.ipa`, prêt à être signé par AltStore Classic.

Si le job échoue, télécharge **NovaStream-Build-Log** et transmets-moi le fichier `build.log` ou une capture du premier message d'erreur. Le journal de compilation est indispensable pour corriger les éventuels problèmes de dépendances/Xcode. Aucun IPA n'est publié si la compilation échoue.

## 3. Installer l'IPA sur l'iPhone depuis Windows

- Suis le guide officiel [AltStore Classic sur Windows](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows) : installe les versions compatibles d'iTunes, iCloud et AltServer.
- Branche l'iPhone en USB, déverrouille-le et accepte « Faire confiance à cet ordinateur ».
- Active la synchronisation Wi-Fi dans iTunes, puis dans AltServer (zone de notification Windows), sélectionne **Install AltStore > ton iPhone**. Saisis ton compte Apple uniquement dans AltServer, jamais dans GitHub ou le code du projet.
- Sur l'iPhone, autorise le profil de développement dans **Réglages > Général > VPN et gestion de l'appareil**, et active **Réglages > Confidentialité et sécurité > Mode développeur** si demandé. Un redémarrage peut être requis.
- Transfère `NovaStream.ipa` dans l'app Fichiers (par exemple iCloud Drive).
- Ouvre AltStore Classic > **My Apps**, touche **+**, sélectionne `NovaStream.ipa` et attends que la signature et l'installation se terminent.

Avec un compte Apple gratuit, la signature expire au bout de 7 jours. Garde AltServer actif sur ton PC et l'iPhone sur le même Wi-Fi pour permettre le renouvellement ; en cas de besoin, utilise **My Apps > Refresh All**. Ne supprime pas NovaStream entre les renouvellements si tu veux conserver les données locales. L'installation peut nécessiter un ajustement si une bibliothèque ou capacité iOS n'est pas compatible avec la signature personnelle.

## 4. Premier test sur l'iPhone 16 Pro Max

- Ouvre NovaStream et ajoute une source IPTV que tu es autorisé à utiliser (URL M3U/M3U8 ou serveur, identifiant et mot de passe Xtream).
- Vérifie la récupération du catalogue et teste une chaîne, un film et un épisode.
- Vérifie le son, l'image, le mode plein écran horizontal, la reprise et la recherche.
- Teste ensuite le PiP, les favoris, le téléchargement et la lecture hors connexion si ton fournisseur le permet.

Aucun abonnement ni contenu IPTV n'est fourni. Le lecteur n'ajoute pas de publicité ; il ne peut pas supprimer les publicités intégrées par le fournisseur dans ses chaînes/flux.

## Structure du projet

```
.github/workflows/build-ipa.yml   Compilation GitHub Actions
scripts/build-ipa.sh               Compilation et empaquetage IPA sans signature
apps/ios/                          Projet Xcode, code Swift, ressources, tests
LICENSE                           Licence MIT et attribution d'origine
PRIVACY_UPSTREAM.md               Politique de confidentialité historique de la base
NOTICE.md                         Notes sur ce fork et les vérifications
```

Le nom technique interne du projet Xcode (`another-iptv-player`) est volontairement conservé pour ne pas casser les schémas et références de tests. Le nom affiché sur l'iPhone est **NovaStream**. Les identifiants sont saisis dans l'application, jamais dans le dépôt.

## Références officielles

- Projet d'origine : https://github.com/bsogulcan/another-iptv-player
- GitHub Desktop : https://docs.github.com/en/desktop/overview/creating-your-first-repository-using-github-desktop
- GitHub Actions : https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/choose-the-runner-for-a-job
- AltStore Windows : https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows
- Signature gratuite Apple : https://developer.apple.com/help/account/basics/about-your-developer-account

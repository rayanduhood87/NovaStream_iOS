# Notes de la version personnelle

**Base** : archive utilisateur `another-iptv-player-ios-v2.4.0.zip`, projet Another IPTV Player, version 2.4.0 (MIT, copyright 2025 Another IPTV Player).

## Modifications
- Projet iOS extrait seul (Android, Flutter, Windows, Web, ressources de publication App Store et workflows historiques non nécessaires écartés).
- Nom NovaStream, version 1.0.0, bundle ID `com.novastream.personalplayer`, suppression de l'équipe de signature d'origine.
- Logo inédit, icônes iOS, couleur d'accent, écran d'accueil, référence au projet d'origine dans À propos, traduction des nouvelles chaînes.
- Suppression du déclencheur et du gestionnaire de demandes de notation App Store.
- Références Xcode aux produits Swift Package Manager harmonisées avec les frameworks déjà liés dans la base.
- Aucun identifiant personnel, abonnement ou URL IPTV réel ajouté.
- Dépendances d'origine et fichiers Package.resolved conservés. Le moteur de lecture n'a pas été réécrit.

## Vérifications et limites
L'inspection du code de l'application ne révèle ni SDK de publicité ni achat intégré ; les cinq dépendances déclarées sont les bibliothèques d'origine (Nuke, GRDB.swift, GRDBQuery, KSPlayer et FFmpegKit). Cette inspection n'est pas un audit complet des dépendances distantes. Les tests Swift d'origine sont conservés ; ils n'ont pas été exécutés dans cet environnement Linux. En particulier, la compilation Xcode, la signature AltStore et la lecture sur appareil restent à confirmer.

Le projet utilise des connexions réseau vers le fournisseur de contenu et les URL de médias, d'EPG, d'images et de bandes-annonces associées. Les identifiants et historiques sont conservés localement par le projet d'origine. Le support des fournisseurs HTTP non chiffrés a été conservé : privilégier HTTPS quand le fournisseur le permet.

## Licences
Le projet d'origine est sous licence MIT (voir LICENSE). Les dépendances Swift Package Manager disposent de leurs propres licences, à respecter en cas de redistribution du binaire. Ce projet est préparé pour une installation personnelle. Ne pas redistribuer de contenu audiovisuel tiers ni réutiliser les identifiants de publication du développeur original.

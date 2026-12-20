# PC Display temporaire sur Mac Apple Silicon

Expérimental. Essai sur table uniquement, aucun drone en vol. La mire et le bureau ont été vus sur Goggles 3 sous Linux. La compatibilité du client officiel 0.4.0 a été testée sur un pont local sous Linux. Le test matériel sur Mac reste à faire.

## Prérequis

- Une session **Tinkerglass temporaire déjà active**, avec PC Display, et une liaison ADB USB déjà autorisée sur tes propres lunettes. Le relais ne démarre pas ADB sur les lunettes. Il refuse le mode installé sur flash.
- [Eyepiece 0.4.0 pour Mac ARM64](https://github.com/tinkerglass-org/eyepiece-pc/releases/tag/v0.4.0). Placer `Eyepiece.app` dans Applications puis quitter l’application avant le test.
- [SDK Platform Tools pour Mac](https://developer.android.com/tools/releases/platform-tools). Lance `Install-ADB.command` dans ce dossier. Le script utilise Homebrew quand disponible, sinon télécharge l’archive officielle Google et l’installe dans `~/Downloads/platform-tools`.
- [Python 3.9 ou plus récent](https://www.python.org/downloads/macos/). Aucune dépendance pip.

Pour compiler le correctif ScreenCaptureKit sur Apple Silicon, lance `Build-Mac.command` dans ce dossier. Le script installe Rust et les bibliothèques FFmpeg via Homebrew, puis produit `target/release/eyepiece-pc`.

## Essai

Sur le Mac, avec Tinkerglass temporaire et ADB déjà actifs, tu peux lancer `bash Lancer-60fps.command`. Le terminal indique où appuyer dans les lunettes. Le Bureau démarre automatiquement après OK sur **PC Display**. La cible est 60 i/s. Le débit réel dépend de la capture et de l’encodage.

Appuie sur **Retour** dans les lunettes pour couper la vidéo, puis sur **Ctrl+C** dans le terminal pour arrêter le relais. Attends la restauration des dossiers avant de débrancher.

Depuis le dossier extrait du dépôt, ouvrir `tools/temporary` dans Terminal. Fermer l’onglet WebUSB pour libérer la connexion et laisser les lunettes au menu principal.

Si `adb devices` affiche `offline`, ferme l’onglet WebUSB, débranche puis rebranche le câble, et relance `Install-ADB.command` avant `Menu.command`.

1. Lancer `bash Menu.command --check` pour contrôler les prérequis sans montage.
2. Lancer `bash Menu.command` et garder ce terminal ouvert. Attendre « Menu prêt ».
3. Dans les lunettes ouvrir **Plus → Tinkerglass → Mods → PC Display** et valider la première ligne **PC Display**. Attendre l’écran de connexion.
4. Dans un second terminal au même endroit, lancer `bash Mire.command`. Après cinq secondes de mire, le pont doit revenir à son écran d’attente.
5. Lancer `bash Bureau.command` pour autoriser le partage du bureau. Accepter la demande macOS pour la capture d’écran si nécessaire. Si macOS demande de relancer le client, le quitter puis relancer Bureau.command. [Autorisations de capture Apple](https://support.apple.com/guide/mac-help/control-access-to-screen-and-system-audio-recording-mchld6aa7d23/mac).

Fermer le client avec **q** puis Entrée. Pour revenir au menu DJI, appuyer sur **Retour** dans les lunettes. En cas de retour en 3D après une vue extérieure, quitter la vue extérieure puis faire Retour et rouvrir PC Display. Le pont tente le retour en 2D à son démarrage.

Pour terminer, sortir de PC Display et fermer le menu de réglages Tinkerglass, puis taper **Ctrl+C** dans le terminal Menu. Attendre la restauration de `run` et `log` avant de débrancher. Le pont vidéo est limité à une heure par lancement. Une coupure USB ou un plantage peut nécessiter un redémarrage des lunettes, qui termine aussi le déploiement temporaire.

## Fonctionnement et limites

Le relais observe le lancement de PC Display par le menu. Le pont existant prend le relais sur une écoute locale, relayée par USB avec un port ADB temporaire. Le bureau démarre uniquement sur demande. Vidéo H.264 mono en 1920 × 1080. Suivi de tête et image dans l’image désactivés.

Le relais nécessite les droits déjà disponibles dans la session Tinkerglass pour monter deux espaces temporaires sur `/data/tinkerglass/run` et `/data/tinkerglass/log`. Les fichiers d’origine sont masqués le temps de l’essai. Les autres mods peuvent être perturbés. Ne pas modifier les réglages ni lancer d’autres mods pendant ce test. Les journaux du système DJI sont indépendants. Le mode Try lui-même peut déjà avoir laissé des traces. Aucune garantie d’absence de traces sur flash.

Le client du fork utilise `--video0`. L’adaptateur local dans `desktop.py` accepte aussi le client officiel 0.4.0. Il convertit uniquement la négociation du plein écran opaque en mode VIDEO0 et relaie les images H.264 sans les réencoder. Le protocole est local et non authentifié. Utiliser uniquement sur un ordinateur de confiance.

Tests sans matériel dans ce dossier avec `python3 -B -m unittest -v test_temporary`. Les scripts lancent un ADB local existant. Ils ne téléchargent ni n’installent de logiciel sur les lunettes.

# 4=20 (v1.1.0)

Jeu de logique mathématique minimaliste pour Android, inspiré de **4=10** (`app.fourequalsten.fourequalsten_app`).

## Télécharger l'APK Android (v1.1.0 — signé Release)
- **Recommandé (smartphones Android 64 bits — 21 Mo)** : [Télécharger 4-equals-20-v1.1.0-arm64-v8a.apk](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.1.0/4-equals-20-v1.1.0-arm64-v8a.apk)
- **Universel (tous appareils Android — 52 Mo)** : [Télécharger 4-equals-20-v1.1.0-universal.apk](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.1.0/4-equals-20-v1.1.0-universal.apk)
- **Appareils Android 32 bits (19 Mo)** : [Télécharger 4-equals-20-v1.1.0-armeabi-v7a.apk](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.1.0/4-equals-20-v1.1.0-armeabi-v7a.apk)

## Fonctionnalités (v1.1.0)
- **Pièces totalement libres et déplaçables** : aucun cadre autour des chiffres ni des symboles `(  +  −  ×  ÷  )`. Glisse-dépose librement chaque chiffre, opérateur et chaque parenthèse `(` ou `)` indépendamment (et retire-les d'un glissement hors de la ligne ou d'un toucher).
- **5 fonds d'écran apaisants variés** : Montagnes nocturnes, Dunes du désert, Océan & Lune, Forêt boréale, Collines brumeuses (mode *Varié* automatique ou sélection manuelle).
- **Panneau d'aide `(?)`** : affiche le numéro de niveau, les chiffres, ta dernière solution et propose *Placer un coup*, *Montrer*, *Appliquer* ou *Niveau suivant →*.
- **Audio natif apaisant** : sons tactiles des pièces, mélodie de victoire et musique d'ambiance calme en boucle (désactivable en 1 clic via `♪` ou les paramètres).
- **Sauvegarde & Transfert inter-téléphones** : code compact `4E20:...` à copier/partager, export/import de fichier `.4e20` et **Android Auto Backup**.

## Modes inclus (1 519 niveaux vérifiés, tous débloqués, sans pub)
| Mode | Difficulté | Niveaux |
| :--- | :---: | ---: |
| **4=20** *(Principal)* | ★★☆☆ | 500 |
| **4=24** | ★★☆☆ | 400 |
| **4=12** | ★☆☆☆ | 100 |
| **4=100** | ★★★☆ | 75 |
| **4=18** | ★★★☆ | 400 |
| **4=4** | ★★★★ | 44 |

+ **Entraînement libre** (puzzles aléatoires infinis pour chaque cible).

## Compilation depuis les sources
```bash
flutter pub get
flutter test
flutter build apk --release
```

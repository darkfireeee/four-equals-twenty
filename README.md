# 4=20 (v1.1.0)

Jeu de logique mathématique minimaliste pour Android, inspiré de **4=10**.

## Nouveautés v1.1.0
- **Pièces totalement libres et déplaçables** : aucun cadre autour des chiffres ni des symboles (`(`, `+`, `−`, `×`, `÷`, `)`). Glisse-dépose librement chaque chiffre, opérateur et chaque parenthèse `(` ou `)` indépendamment (et retire-les d'un glissement hors de la ligne ou d'un toucher).
- **Ciel étoilé et montagnes nocturnes** : ambiance minimaliste et apaisante fidèle à *4=10*, avec panneau d'aide **`(?)`** intégré permettant de placer un coup étape par étape ou d'afficher la solution.
- **Sons tactiles & musique paisible** : sons doux lors de la prise, pose et suppression des pièces + musique d'ambiance calme en boucle continue (désactivable en 1 clic dans la barre supérieure ou dans les paramètres).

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

## Compilation APK
```bash
flutter pub get
flutter test
flutter build apk --release
```

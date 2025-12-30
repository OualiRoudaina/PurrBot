# Dossier des Images

Ce dossier contient les images et logos de l'application.

## Logo de l'application

Placez votre logo ici avec le nom `logo.png` ou `logo.jpg`.

### Formats recommandés :
- **PNG** avec transparence (recommandé)
- **JPG** si pas de transparence nécessaire
- **SVG** (nécessite le package `flutter_svg`)

### Tailles recommandées :
- **Logo principal** : 512x512 pixels (pour l'icône de l'app)
- **Logo pour l'interface** : 256x256 pixels ou 128x128 pixels
- **Favicon** : 32x32 ou 64x64 pixels

## Utilisation dans l'application

Le logo peut être utilisé dans :
- La page de login
- Le dashboard
- L'icône de l'application
- Les splash screens

### Exemple de code pour utiliser le logo :

```dart
Image.asset(
  'assets/images/logo.png',
  width: 100,
  height: 100,
)
```

Ou avec un AssetImage :

```dart
Image(
  image: AssetImage('assets/images/logo.png'),
  width: 100,
  height: 100,
)
```

## Fichiers à ajouter

1. `logo.png` - Logo principal de l'application
2. `logo_small.png` - Version petite du logo (optionnel)
3. `icon.png` - Icône pour l'application (optionnel)


# Instructions pour ajouter le logo

## Étapes pour ajouter votre logo

1. **Préparez votre logo**
   - Format recommandé : PNG avec transparence
   - Taille recommandée : 512x512 pixels (ou plus)
   - Nom du fichier : `logo.png`

2. **Placez le fichier**
   - Copiez votre fichier `logo.png` dans ce dossier : `assets/images/logo.png`

3. **Vérifiez la configuration**
   - Le fichier `pubspec.yaml` est déjà configuré pour inclure les assets
   - Exécutez `flutter pub get` pour mettre à jour les dépendances

4. **Utilisation dans l'application**
   - Le logo sera automatiquement utilisé dans :
     - La page de login (affiché en grand)
     - L'AppBar (optionnel, peut être ajouté)
   - Si le logo n'existe pas, une icône par défaut (🐱) sera affichée

## Formats supportés

- ✅ PNG (recommandé)
- ✅ JPG/JPEG
- ✅ GIF
- ⚠️ SVG (nécessite le package `flutter_svg`)

## Tailles recommandées

| Usage | Taille | Nom du fichier |
|-------|--------|----------------|
| Logo principal | 512x512 px | `logo.png` |
| Logo petit | 128x128 px | `logo_small.png` (optionnel) |
| Icône app | 1024x1024 px | `icon.png` (pour les stores) |

## Exemple de code

Le logo est déjà intégré dans l'application via le widget `AppLogo` :

```dart
// Utilisation simple
AppLogo(
  width: 100,
  height: 100,
)

// Sans arrière-plan
AppLogo(
  width: 100,
  height: 100,
  showBackground: false,
)

// Logo petit pour AppBar
AppLogoSmall(
  size: 32,
)
```

## Vérification

Après avoir ajouté votre logo :

1. Redémarrez l'application (hot restart)
2. Le logo devrait apparaître à la place de l'icône par défaut
3. Si vous voyez toujours l'icône 🐱, vérifiez :
   - Le nom du fichier est exactement `logo.png`
   - Le fichier est bien dans `assets/images/`
   - Vous avez exécuté `flutter pub get`
   - Vous avez fait un hot restart (pas juste hot reload)

## Support

Si vous avez des problèmes :
- Vérifiez que le chemin dans `pubspec.yaml` est correct
- Vérifiez les logs Flutter pour les erreurs de chargement d'assets
- Assurez-vous que le fichier n'est pas corrompu


import 'package:flutter/material.dart';

/// Widget pour afficher le logo de l'application
/// 
/// Utilise le logo depuis assets/images/logo.png si disponible,
/// sinon affiche une icône par défaut
class AppLogo extends StatelessWidget {
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final bool showBackground;

  const AppLogo({
    super.key,
    this.width,
    this.height,
    this.backgroundColor,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = width ?? 100;
    
    return Container(
      width: logoSize,
      height: logoSize,
      decoration: showBackground
          ? BoxDecoration(
              color: backgroundColor ?? Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            )
          : null,
      child: ClipOval(
        child: Container(
          padding: showBackground ? const EdgeInsets.all(12) : null,
          child: _buildLogo(),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final logoSize = width ?? 100;
    final imageSize = showBackground ? logoSize * 0.76 : logoSize;
    
    // Essayer de charger le logo depuis les assets
    return Image.asset(
      'assets/images/logoIOT.png',
      width: imageSize,
      height: imageSize,
      fit: BoxFit.cover, // Utiliser cover pour remplir le cercle
      errorBuilder: (context, error, stackTrace) {
        // Si logoIOT.png n'existe pas, essayer logo.png
        return Image.asset(
          'assets/images/logo.png',
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover, // Utiliser cover pour remplir le cercle
          errorBuilder: (context, error, stackTrace) {
            // Si aucun logo n'existe, afficher l'icône par défaut
            return _buildDefaultIcon();
          },
        );
      },
    );
  }

  Widget _buildDefaultIcon() {
    return Icon(
      Icons.pets,
      size: width != null ? width! * 0.8 : 80,
      color: Colors.white,
    );
  }
}

/// Widget pour afficher le logo dans l'AppBar
class AppLogoSmall extends StatelessWidget {
  final double size;
  final Color? iconColor;

  const AppLogoSmall({
    super.key,
    this.size = 32,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    // Déterminer la couleur de l'icône selon le contexte
    final color = iconColor ?? 
        (Theme.of(context).brightness == Brightness.dark 
            ? Colors.white 
            : Colors.black87);
    
    // Essayer de charger le logo depuis les assets
    return Image.asset(
      'assets/images/logoIOT.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Si logoIOT.png n'existe pas, essayer logo.png
        return Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Si aucun logo n'existe, afficher l'icône par défaut
            return Icon(
              Icons.pets,
              size: size,
              color: color,
            );
          },
        );
      },
    );
  }
}

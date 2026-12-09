import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Kartu bergaya Pastel Oil Painting / Impasto dengan bayangan lembut bertumpuk.
class ImpastoCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final String? textureAsset;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const ImpastoCard({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.cardWhite,
    this.textureAsset,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.5,
          ),
          // Efek cat timbul (impasto) dengan highlight atas & shadow lembut bawah
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8E857B).withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.9),
              blurRadius: 6,
              offset: const Offset(-2, -2),
            ),
          ],
          image: textureAsset != null
              ? DecorationImage(
                  image: AssetImage(textureAsset!),
                  fit: BoxFit.cover,
                  opacity: 0.35,
                )
              : null,
        ),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

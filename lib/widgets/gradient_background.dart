import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final String? imageAsset;
  const GradientBackground({super.key, required this.child, this.imageAsset});

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      if (imageAsset != null)
        Image.asset(imageAsset!, fit: BoxFit.cover)
      else
        const SizedBox.shrink(),
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: imageAsset == null
                ? AppTheme.brandGradient.colors
                : [
                    AppTheme.indigoDeep.withOpacity(.65),
                    const Color.fromARGB(255, 0, 0, 0).withOpacity(.85)
                  ],
          ),
        ),
      ),
      SafeArea(child: child),
    ]);
  }
}

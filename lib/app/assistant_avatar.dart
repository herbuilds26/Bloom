import 'package:flutter/material.dart';
import 'living_lily.dart';
import 'theme.dart';

/// A botanical Lily profile picture avatar for Bloom Assistant.
/// Displays the signature blooming Stargazer Lily portrait.
class BloomAssistantAvatar extends StatelessWidget {
  const BloomAssistantAvatar({
    super.key,
    this.size = 46,
    this.showOnlineBadge = false,
  });

  final double size;
  final bool showOnlineBadge;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFF2F6),
            BloomTheme.peach.withValues(alpha: 0.5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: BloomTheme.plum.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: BloomTheme.peach.withValues(alpha: 0.9),
          width: 1.5,
        ),
      ),
      child: ClipOval(
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              LivingLily(
                size: size * 1.16,
                showStem: false,
                interactive: false,
              ),
              Image.asset(
                'assets/images/bloom_lily_master.png',
                width: size * 0.95,
                height: size * 0.95,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );

    if (!showOnlineBadge) {
      return avatar;
    }

    final badgeSize = (size * 0.26).clamp(8.0, 14.0).toDouble();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

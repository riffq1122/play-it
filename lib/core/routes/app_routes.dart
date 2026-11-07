import 'package:flutter/material.dart';

import '../../features/impostor/screens/challenge_spin_wheel_screen.dart';
import '../../features/impostor/screens/challenge_tod_screen.dart';
import '../../features/impostor/screens/discussion_screen.dart';
import '../../features/impostor/screens/elimination_screen.dart';
import '../../features/impostor/screens/play_screen.dart';
import '../../features/impostor/screens/result_screen.dart';
import '../../features/impostor/screens/setup_screen.dart';
import '../../features/impostor/screens/voting_screen.dart';
import '../../features/impostor/screens/word_bank_screen.dart';
import '../../features/impostor/screens/word_reveal_screen.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../strings/app_strings.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const ludo = '/ludo';
  static const barricade = '/barricade';
  static const handslap = '/handslap';
  static const impostor = '/impostor';
  static const impostorReveal = '/impostor/reveal';
  static const impostorPlay = '/impostor/play';
  static const impostorDiscussion = '/impostor/discussion';
  static const impostorVoting = '/impostor/voting';
  static const impostorElimination = '/impostor/elimination';
  static const impostorResult = '/impostor/result';
  static const impostorSpinWheel = '/impostor/challenge/spinwheel';
  static const impostorTod = '/impostor/challenge/tod';
  static const wordBank = '/word-bank';
  static const spinwheel = '/spinwheel';
  static const tod = '/tod';

  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings,
    Widget homeWidget,
  ) {
    Widget page;
    switch (settings.name) {
      case home:
        page = homeWidget;
        break;
      case ludo:
        page = const PlaceholderGameScreen(
          title: AppStrings.ludo,
          icon: Icons.casino_rounded,
          color: ClayColors.skyDeep,
          gradient: ClayColors.handSlapGradient,
        );
        break;
      case barricade:
        page = const PlaceholderGameScreen(
          title: AppStrings.barricade,
          icon: Icons.shield_rounded,
          color: ClayColors.mintDeep,
          gradient: ClayColors.impostorGradient,
        );
        break;
      case handslap:
        page = const PlaceholderGameScreen(
          title: AppStrings.handSlap,
          icon: Icons.back_hand_rounded,
          color: ClayColors.amberDeep,
          gradient: ClayColors.barricadeGradient,
        );
        break;
      case impostor:
        page = const ImpostorSetupScreen();
        break;
      case impostorReveal:
        page = const WordRevealScreen();
        break;
      case impostorPlay:
        page = const PlayScreen();
        break;
      case impostorDiscussion:
        page = const DiscussionScreen();
        break;
      case impostorVoting:
        page = const VotingScreen();
        break;
      case impostorElimination:
        page = const EliminationScreen();
        break;
      case impostorResult:
        page = const ResultScreen();
        break;
      case impostorSpinWheel:
        page = const ChallengeSpinWheelScreen();
        break;
      case impostorTod:
        page = const ChallengeTodScreen();
        break;
      case wordBank:
        page = const WordBankScreen();
        break;
      case spinwheel:
        page = const PlaceholderGameScreen(
          title: AppStrings.spinWheel,
          icon: Icons.donut_large_rounded,
          color: ClayColors.lavenderDeep,
          gradient: ClayColors.spinWheelGradient,
        );
        break;
      case tod:
        page = const PlaceholderGameScreen(
          title: AppStrings.truthOrDare,
          icon: Icons.style_rounded,
          color: ClayColors.violetDeep,
          gradient: ClayColors.todGradient,
        );
        break;
      default:
        page = homeWidget;
    }

    return PageRouteBuilder(
      settings: settings,
      opaque: true,
      pageBuilder: (context, animation, secondaryAnimation) =>
          RepaintBoundary(child: page),
      transitionDuration: ClayDurations.route,
      reverseTransitionDuration: ClayDurations.route,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        final enterCurve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );

        final bgAlpha = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
          reverseCurve: const Interval(0.65, 1.0, curve: Curves.easeIn),
        );

        final bgColor = context.clay.background;

        return AnimatedBuilder(
          animation: bgAlpha,
          builder: (context, movedChild) {
            final a = bgAlpha.value;
            if (a <= 0.01) return const SizedBox.shrink();
            return ColoredBox(
              color: bgColor.withValues(alpha: a),
              child: movedChild,
            );
          },
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(enterCurve),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.88, end: 1.0).animate(enterCurve),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class PlaceholderGameScreen extends StatelessWidget {
  const PlaceholderGameScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.gradient,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClaySurface(
                  color: color,
                  gradient: gradient,
                  shadowColor: color,
                  radius: ClayRadius.lg,
                  width: 112,
                  height: 112,
                  child: Center(
                    child: ClaySphere(
                      diameter: 56,
                      color: ClayColors.white,
                      icon: icon,
                      iconColor: color,
                      iconSize: 28,
                      hasHaloRing: true,
                    ),
                  ),
                ),
                const SizedBox(height: ClaySpace.s20),
                Text(
                  title,
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s8),
                Text(
                  AppStrings.comingSoon,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s20),
                ClayPressable(
                  onTap: () => Navigator.of(context).pop(),
                  semanticLabel: AppStrings.backToHome,
                  builder: (context, pressed) {
                    return ClaySurface(
                      color: ClayColors.primary,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFDF85), ClayColors.primary],
                      ),
                      shadowColor: ClayColors.amberDeep,
                      radius: ClayRadius.md,
                      pressed: pressed,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s20,
                        vertical: ClaySpace.s12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_back_rounded,
                            size: 18,
                            color: ClayColors.navy,
                          ),
                          const SizedBox(width: ClaySpace.s8),
                          Text(
                            AppStrings.backToHome,
                            style: ClayText.button.copyWith(
                              color: ClayColors.navy,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

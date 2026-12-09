import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../providers/word_bank_controller.dart';

class ImpostorScaffold extends StatelessWidget {
  const ImpostorScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.trailingAction,
    this.drawer,
    this.endDrawer,
    this.confirmExitOnBack = false,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? trailingAction;
  final Widget? drawer;
  final Widget? endDrawer;
  final bool confirmExitOnBack;
  final VoidCallback? onBack;

  Future<bool> _showExitDialog(BuildContext context) async {
    final c = context.clay;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClaySurface(
              color: c.surface,
              shadowColor: ClayColors.coralDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ImpostorStrings.exitDialogTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    ImpostorStrings.exitDialogMessage,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: ImpostorStrings.cancel,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.cancel,
                                style: ClayText.button.copyWith(color: c.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(true),
                          semanticLabel: ImpostorStrings.exitGame,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.coralLight,
                            gradient: ClayColors.impostorGradient,
                            shadowColor: ClayColors.coralDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.exitGame,
                                style: ClayText.button.copyWith(color: c.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  Future<void> _handleBackTap(BuildContext context) async {
    if (onBack != null) {
      onBack!();
      return;
    }

    if (confirmExitOnBack) {
      final shouldExit = await _showExitDialog(context);
      if (!shouldExit || !context.mounted) return;
      context.read<WordBankController>().clearCustomWord();
      Navigator.of(context).popUntil(
        (route) =>
            route.settings.name == AppRoutes.impostor || route.isFirst,
      );
      return;
    }

    if (ModalRoute.of(context)?.settings.name == AppRoutes.impostor) {
      context.read<WordBankController>().clearCustomWord();
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    final scaffold = Scaffold(
      backgroundColor: c.background,
      drawer: drawer,
      endDrawer: endDrawer,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ClaySize.maxContentWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClayPressable(
                        onTap: () => _handleBackTap(context),
                        semanticLabel: ImpostorStrings.backButtonSemanticLabel,
                        builder: (context, pressed) => ClaySurface(
                          color: ClayColors.white,
                          shadowColor: ClayColors.skyDeep,
                          radius: ClayRadius.sm,
                          pressed: pressed,
                          width: ClaySize.minTouch,
                          height: ClaySize.minTouch,
                          child: Center(
                            child: ExcludeSemantics(
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 22,
                                color: c.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: ClayText.headline.copyWith(color: c.ink),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: ClaySpace.s4),
                              Text(
                                subtitle!,
                                style: ClayText.caption.copyWith(
                                  color: c.secondaryText,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailingAction != null) ...[
                        const SizedBox(width: ClaySpace.s12),
                        trailingAction!,
                      ],
                    ],
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!confirmExitOnBack) {
      return scaffold;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await _showExitDialog(context);
        if (shouldExit && context.mounted) {
          context.read<WordBankController>().clearCustomWord();
          Navigator.of(context).popUntil(
            (route) =>
                route.settings.name == AppRoutes.impostor || route.isFirst,
          );
        }
      },
      child: scaffold,
    );
  }
}

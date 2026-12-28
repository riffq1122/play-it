import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings/app_locale.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_responsive.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/entrance_animation.dart';
import '../settings/providers/settings_controller.dart';
import '../settings/screens/settings_page.dart';
import 'challenge_card.dart';
import 'game_card.dart';
import 'home_header.dart';
import 'pages/word_bank_hub_page.dart';
import 'section_heading.dart';
import 'widgets/clay_bottom_dock.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _pageController = PageController(initialPage: 1);
  int _currentIndex = 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDockTap(int index) {
    if (index == _currentIndex) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(index);
      return;
    }
    _pageController.animateToPage(
      index,
      duration: ClayDurations.route,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              children: const [
                _KeepAliveTab(child: WordBankHubPage()),
                _KeepAliveTab(child: _BerandaPage()),
                _KeepAliveTab(child: SettingsPage()),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: r.dockBottomOffset),
                  child: ClayBottomDock(
                    currentIndex: _currentIndex,
                    onTap: _onDockTap,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child});

  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _BerandaPage extends StatelessWidget {
  const _BerandaPage();

  @override
  Widget build(BuildContext context) {
    context.select<SettingsController, AppLanguage>((s) => s.language);
    final r = ClayResponsive.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ClaySize.maxContentWidth),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: r.pageScrollPadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EntranceAnimation(index: 0, child: HomeHeader()),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(AppStrings.chooseGame),
                    const SizedBox(height: ClaySpace.s10),
                    const GameGrid(),
                  ],
                ),
              ),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(AppStrings.challenges),
                    const SizedBox(height: ClaySpace.s10),
                    const ChallengeRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

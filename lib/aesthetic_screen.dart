
import 'package:material_ui/material_ui.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';

class AestheticPickerScreen extends StatefulWidget {
  const AestheticPickerScreen({
    super.key,
    required this.user,
    required this.onSaved,
    required this.onLogout,
    this.onCancel,
  });

  final User user;
  final void Function(String) onSaved;
  final VoidCallback onLogout;
  final VoidCallback? onCancel;

  @override
  State<AestheticPickerScreen> createState() =>
      _AestheticPickerScreenState();
}

class _AestheticPickerScreenState
    extends State<AestheticPickerScreen> {

  late String? _selected = widget.user.aesthetic;

  bool _saving = false;

  // ======================= SAVE AESTHETIC =======================

  Future<void> _save() async {
    if (_saving || _selected == null) return;

    final selected = _selected!;

    setState(() => _saving = true);

    try {
      await db.setAesthetic(
        widget.user.id,
        selected,
      );

      if (mounted) {
        widget.onSaved(selected);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ======================= AESTHETIC SCREEN =======================

  @override
  Widget build(BuildContext context) {
    final picked = aestheticById(_selected);

    final accent = picked == null
        ? AppColors.brand
        : Color(picked.color);

    // Read the current global Light/Dark Mode.
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    // Keep the selected aesthetic colour without
    // overriding the user's saved theme preference.
    final currentTheme = appTheme(
      accent,
      isDarkMode: isDarkMode,
    );

    return AnimatedTheme(
      data: currentTheme,

      child: Scaffold(
        extendBody: true,

        body: GlowBackground(
          color: accent,

          child: SafeArea(
            bottom: false,

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1000,
                ),

                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _topBar(isDarkMode),
                    ),

                    SliverToBoxAdapter(
                      child: _heading(
                        accent,
                        isDarkMode,
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        130,
                      ),

                      sliver: SliverGrid(
                        gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.8,
                        ),

                        delegate: SliverChildBuilderDelegate(
                              (context, i) => _AestheticCard(
                            number: i + 1,

                            a: aesthetics[i],

                            selected:
                            aesthetics[i].id == _selected,

                            onTap: () {
                              if (_saving) return;

                              setState(() {
                                _selected = aesthetics[i].id;
                              });
                            },
                          ),

                          childCount: aesthetics.length,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        bottomNavigationBar: _saveBar(
          picked,
          currentTheme.scaffoldBackgroundColor,
        ),
      ),
    );
  }

  // ======================= TOP BAR =======================

  Widget _topBar(bool isDarkMode) {
    final foreground = isDarkMode
        ? Colors.white70
        : Colors.black87;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        8,
        4,
        12,
        0,
      ),

      child: Row(
        children: [
          // Back to wardrobe.
          if (widget.onCancel != null)
            IconButton(
              tooltip: 'Back to my wardrobe',

              onPressed: widget.onCancel,

              icon: Icon(
                Icons.arrow_back_rounded,
                color: foreground,
              ),
            ),

          const Spacer(),

          // Logout button.
          TextButton.icon(
            onPressed: widget.onLogout,

            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
            ),

            label: const Text('Log out'),

            style: TextButton.styleFrom(
              foregroundColor: foreground,
            ),
          ),
        ],
      ),
    );
  }

  // ======================= SCREEN HEADING =======================

  Widget _heading(
      Color accent,
      bool isDarkMode,
      ) {
    final foreground = isDarkMode
        ? Colors.white
        : const Color(0xFF202124);

    final secondaryText = isDarkMode
        ? Colors.white60
        : Colors.black54;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        24,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Eyebrow(
            'Hey ${displayName(widget.user.email)}',
          ),

          const SizedBox(height: 10),

          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: "What's your ",
                ),

                TextSpan(
                  text: 'vibe?',

                  style: TextStyle(
                    fontStyle: FontStyle.italic,

                    color: readable(
                      accent,
                      isDarkMode: isDarkMode,
                    ),
                  ),
                ),
              ],
            ),

            style: serif(
              44,
              color: foreground,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Pick the aesthetic that feels most like you. '
                'You can change it any time.',

            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ======================= SAVE BUTTON =======================

  /// Save my aesthetic button with a theme-aware background.
  Widget _saveBar(
      Aesthetic? picked,
      Color background,
      ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,

          end: Alignment.bottomCenter,

          stops: const [
            0,
            0.45,
            1,
          ],

          // Adaptive gradient for Light and Dark Mode.
          colors: [
            background.withValues(alpha: 0),
            background.withValues(alpha: 0.9),
            background,
          ],
        ),
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            28,
            20,
            16,
          ),

          child: Center(
            heightFactor: 1,

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),

              child: SizedBox(
                width: double.infinity,

                child: FilledButton.icon(
                  onPressed: picked == null || _saving
                      ? null
                      : _save,

                  icon: const Icon(
                    Icons.check_rounded,
                  ),

                  label: Text(
                    picked == null
                        ? 'Pick an aesthetic'
                        : 'Save my aesthetic',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= AESTHETIC CARD =======================

class _AestheticCard extends StatelessWidget {
  const _AestheticCard({
    required this.number,
    required this.a,
    required this.selected,
    required this.onTap,
  });

  final int number;

  final Aesthetic a;

  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Color(a.color);

    final radius = BorderRadius.circular(24);

    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    // Preserve the dark gradient card design.
    const cardBackground = Color(0xFF16161B);

    final cardAccent = isDarkMode
        ? c.withValues(
      alpha: selected ? 0.85 : 0.5,
    )
        : Color.alphaBlend(
      c.withValues(
        alpha: selected ? 0.85 : 0.5,
      ),
      cardBackground,
    );

    return AnimatedScale(
      scale: selected ? 1.03 : 1.0,

      duration: const Duration(
        milliseconds: 220,
      ),

      curve: Curves.easeOutBack,

      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 220,
        ),

        decoration: BoxDecoration(
          borderRadius: radius,

          gradient: LinearGradient(
            begin: Alignment.topRight,

            end: Alignment.bottomLeft,

            stops: const [0, 0.8],

            colors: [
              cardAccent,
              cardBackground,
            ],
          ),

          border: Border.all(
            color: selected
                ? c
                : Colors.white.withValues(alpha: 0.08),

            width: selected ? 2 : 1,
          ),

          boxShadow: [
            if (selected)
              BoxShadow(
                color: c.withValues(
                  alpha: 0.45,
                ),

                blurRadius: 30,

                spreadRadius: -6,

                offset: const Offset(
                  0,
                  12,
                ),
              ),
          ],
        ),

        child: Material(
          type: MaterialType.transparency,

          child: InkWell(
            borderRadius: radius,

            onTap: onTap,

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      // Aesthetic icon.
                      Container(
                        width: 40,
                        height: 40,

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          color: Colors.black.withValues(
                            alpha: 0.25,
                          ),

                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),

                        child: Icon(
                          aestheticIcon(a.id),

                          size: 20,

                          color: Colors.white,
                        ),
                      ),

                      const Spacer(),

                      // Selected check mark or card number.
                      AnimatedSwitcher(
                        duration: const Duration(
                          milliseconds: 200,
                        ),

                        child: selected
                            ? const Icon(
                          Icons.check_circle_rounded,

                          key: ValueKey('on'),

                          color: Colors.white,

                          size: 26,
                        )
                            : Text(
                          number
                              .toString()
                              .padLeft(2, '0'),

                          key: const ValueKey('off'),

                          style: serif(
                            18,

                            weight: FontWeight.w400,

                            style: FontStyle.italic,

                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Aesthetic name.
                  // Keep white text because cards remain dark.
                  Text(
                    a.name,

                    style: serif(
                      22,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Aesthetic description.
                  Text(
                    a.vibe,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

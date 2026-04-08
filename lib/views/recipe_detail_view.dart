import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/recipe_model.dart';
import '../services/localization_service.dart';
import '../services/theme_service.dart';
import '../viewmodels/recipe_viewmodel.dart';

class RecipeDetailView extends StatefulWidget {
  final RecipeModel recipe;

  const RecipeDetailView({super.key, required this.recipe});

  @override
  State<RecipeDetailView> createState() => _RecipeDetailViewState();
}

class _RecipeDetailViewState extends State<RecipeDetailView> {
  late RecipeModel _recipe;
  bool _feedbackGiven = false;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
  }

  String get _categoryEmoji =>
      _recipe.category == 'beverage' ? '🍵' : '🍽️';

  Color _difficultyColor(String d) {
    switch (d) {
      case 'easy':
        return AppTheme.successGreen;
      case 'medium':
        return AppTheme.warningOrange;
      case 'hard':
        return AppTheme.errorRed;
      default:
        return AppTheme.primaryGold;
    }
  }

  Future<void> _toggleFavorite() async {
    final vm = context.read<RecipeViewModel>();
    await vm.toggleFavorite(_recipe);
    if (!mounted) return;
    setState(() {
      _recipe = _recipe.copyWith(isFavorite: !_recipe.isFavorite);
    });
  }

  Future<void> _giveFeedback(bool liked) async {
    if (_feedbackGiven) return;
    final vm = context.read<RecipeViewModel>();
    await vm.saveFeedback(_recipe.id, liked);
    if (!mounted) return;
    setState(() {
      _feedbackGiven = true;
      _recipe = _recipe.copyWith(liked: liked);
    });
    final loc = context.read<LocalizationService>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc('feedback_thanks')),
        backgroundColor:
            liked ? AppTheme.successGreen : AppTheme.errorRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final surface = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final surface2 = isDark ? AppTheme.darkSurface2 : AppTheme.lightSurface2;
    final outline = isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final diffColor = _difficultyColor(_recipe.difficulty);
    final isFav = context.watch<RecipeViewModel>().isFavorite(_recipe.id);

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ──────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkSurface2
                      : AppTheme.lightSurface2,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: textPrimary,
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: _toggleFavorite,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSurface2
                        : AppTheme.lightSurface2,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      isFav
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      size: 20,
                      color: isFav ? AppTheme.primaryGold : textSecondary,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryGold.withValues(alpha: 0.8),
                      AppTheme.primaryGold.withValues(alpha: 0.3),
                      isDark
                          ? AppTheme.darkBg
                          : AppTheme.lightBg,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Category emoji
                        Text(_categoryEmoji,
                            style: const TextStyle(fontSize: 40)),
                        const SizedBox(height: 8),
                        // Title
                        Text(
                          _recipe.title,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.6,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Badges
                        Row(
                          children: [
                            _Badge(
                                label: _recipe.difficulty,
                                color: diffColor),
                            const SizedBox(width: 8),
                            _Badge(
                              label: _recipe.category == 'beverage'
                                  ? loc('category_beverage')
                                  : loc('category_food'),
                              color: AppTheme.primaryGold,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ─── Body ─────────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Description
                if (_recipe.description.isNotEmpty) ...[
                  Text(
                    _recipe.description,
                    style: TextStyle(
                      fontSize: 15,
                      color: textSecondary,
                      height: 1.5,
                      letterSpacing: -0.1,
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                  const SizedBox(height: 20),
                ],

                // Stats row
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outline),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        icon: Icons.access_time_rounded,
                        label: loc('prep_time'),
                        value: _recipe.prepTime.isNotEmpty
                            ? _recipe.prepTime
                            : '—',
                        isDark: isDark,
                      ),
                      Container(width: 1, height: 40, color: outline),
                      _StatItem(
                        icon: Icons.people_rounded,
                        label: loc('servings'),
                        value: '${_recipe.servings} ${loc('portion')}',
                        isDark: isDark,
                      ),
                    ],
                  ),
                ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // Ingredients
                _SectionHeader(
                    label: loc('recipe_ingredients'),
                    icon: '🧂',
                    textColor: textPrimary),
                const SizedBox(height: 12),
                ...List.generate(_recipe.ingredients.length, (i) {
                  return _ListItem(
                    text: _recipe.ingredients[i],
                    leading: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGold.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryGold,
                          ),
                        ),
                      ),
                    ),
                    textColor: textPrimary,
                    surface: surface2,
                    index: i,
                  );
                }),

                const SizedBox(height: 28),

                // Steps
                _SectionHeader(
                    label: loc('recipe_steps'),
                    icon: '📝',
                    textColor: textPrimary),
                const SizedBox(height: 12),
                ...List.generate(_recipe.steps.length, (i) {
                  return _StepItem(
                    index: i,
                    text: _recipe.steps[i],
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    surface: surface,
                    outline: outline,
                  );
                }),

                // Tips
                if (_recipe.tips.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeader(
                      label: loc('recipe_tips'),
                      icon: '💡',
                      textColor: textPrimary),
                  const SizedBox(height: 12),
                  ...List.generate(_recipe.tips.length, (i) {
                    return _ListItem(
                      text: _recipe.tips[i],
                      leading: const Text('💡',
                          style: TextStyle(fontSize: 16)),
                      textColor: textPrimary,
                      surface: surface2,
                      index: i,
                    );
                  }),
                ],

                const SizedBox(height: 36),

                // Feedback section
                if (_recipe.liked == null) ...[
                  _FeedbackSection(
                    question: loc('feedback_question'),
                    likeLabel: loc('feedback_like'),
                    dislikeLabel: loc('feedback_dislike'),
                    onLike: () => _giveFeedback(true),
                    onDislike: () => _giveFeedback(false),
                    isDark: isDark,
                  ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideY(
                        begin: 0.2,
                        end: 0,
                        duration: 500.ms,
                        curve: Curves.easeOut,
                      ),
                ] else ...[
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _recipe.liked == true
                              ? Icons.thumb_up_rounded
                              : Icons.thumb_down_rounded,
                          color: _recipe.liked == true
                              ? AppTheme.successGreen
                              : AppTheme.errorRed,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          loc('feedback_thanks'),
                          style: TextStyle(
                            fontSize: 14,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(
                    height: MediaQuery.of(context).padding.bottom + 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return Column(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryGold),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: textSecondary),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final String icon;
  final Color textColor;

  const _SectionHeader(
      {required this.label, required this.icon, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textColor,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _ListItem extends StatelessWidget {
  final Widget leading;
  final String text;
  final Color textColor;
  final Color surface;
  final int index;

  const _ListItem({
    required this.leading,
    required this.text,
    required this.textColor,
    required this.surface,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  color: textColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 150 + index * 60))
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.1, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}

class _StepItem extends StatefulWidget {
  final int index;
  final String text;
  final Color textPrimary;
  final Color textSecondary;
  final Color surface;
  final Color outline;

  const _StepItem({
    required this.index,
    required this.text,
    required this.textPrimary,
    required this.textSecondary,
    required this.surface,
    required this.outline,
  });

  @override
  State<_StepItem> createState() => _StepItemState();
}

class _StepItemState extends State<_StepItem> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _done = !_done),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _done
                ? AppTheme.successGreen.withValues(alpha: 0.08)
                : widget.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _done
                  ? AppTheme.successGreen.withValues(alpha: 0.4)
                  : widget.outline,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _done
                      ? AppTheme.successGreen
                      : AppTheme.primaryGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: _done
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : Text(
                          '${widget.index + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryGold,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.text,
                  style: TextStyle(
                    fontSize: 14,
                    color: _done
                        ? widget.textSecondary
                        : widget.textPrimary,
                    height: 1.5,
                    decoration:
                        _done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 200 + widget.index * 70))
        .fadeIn(duration: 350.ms)
        .slideX(begin: -0.1, end: 0, duration: 350.ms, curve: Curves.easeOut);
  }
}

class _FeedbackSection extends StatelessWidget {
  final String question;
  final String likeLabel;
  final String dislikeLabel;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final bool isDark;

  const _FeedbackSection({
    required this.question,
    required this.likeLabel,
    required this.dislikeLabel,
    required this.onLike,
    required this.onDislike,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final outline = isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: outline),
      ),
      child: Column(
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _FeedbackButton(
                  icon: Icons.thumb_up_rounded,
                  label: likeLabel,
                  color: AppTheme.successGreen,
                  onTap: onLike,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FeedbackButton(
                  icon: Icons.thumb_down_rounded,
                  label: dislikeLabel,
                  color: AppTheme.errorRed,
                  onTap: onDislike,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FeedbackButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

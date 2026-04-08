import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/localization_service.dart';
import '../services/theme_service.dart';
import '../services/constants.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../viewmodels/recipe_viewmodel.dart';
import 'recipe_detail_view.dart';
import 'widgets/item_selector.dart';
import 'widgets/difficulty_selector.dart';
import 'widgets/ingredient_input.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeBody();
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _onGenerate(BuildContext context) async {
    final vm = context.read<HomeViewModel>();
    final settings = context.read<SettingsViewModel>();
    final loc = context.read<LocalizationService>();
    final recipeVm = context.read<RecipeViewModel>();

    if (!settings.hasApiKey) {
      _showError(context, loc('error_no_api_key'));
      return;
    }

    vm.setExtraNotes(_notesController.text);

    final recipe = await vm.generateRecipe(
      apiKey: settings.apiKey,
      languageCode: settings.languageCode,
    );

    if (!context.mounted) return;

    if (recipe != null) {
      recipeVm.refresh();
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => RecipeDetailView(recipe: recipe),
        ),
      );
    } else {
      _showError(context, vm.errorMessage);
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        backgroundColor: AppTheme.errorRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationService>();
    final vm = context.watch<HomeViewModel>();
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final surface2 =
        isDark ? AppTheme.darkSurface2 : AppTheme.lightSurface2;
    final outline =
        isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ─── Header ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                left: 20,
                right: 20,
                bottom: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryGold, Color(0xFFFF8C00)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Center(
                          child: Text('✨', style: TextStyle(fontSize: 20)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 400.ms).slideY(
                        begin: -0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOut,
                      ),
                  const SizedBox(height: 8),
                  Text(
                    loc('tagline'),
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                      letterSpacing: -0.1,
                    ),
                  ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ),

          // ─── Content ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Item selection section
                _SectionLabel(
                  label: loc('select_category'),
                  textColor: textPrimary,
                ),
                const SizedBox(height: 12),
                ItemSelectorRows(
                  beveragesLabel: loc('beverages_section'),
                  foodsLabel: loc('foods_section'),
                  selectedKey: vm.selectedItem,
                  onSelect: (key) =>
                      context.read<HomeViewModel>().setSelectedItem(key),
                  beverageItems: AppConstants.recipeItems
                      .where((i) => i['category'] == 'beverage')
                      .map((i) => {
                            'key': i['key']!,
                            'emoji': i['emoji']!,
                            'label': loc('item_${i['key']}'),
                          })
                      .toList(),
                  foodItems: AppConstants.recipeItems
                      .where((i) => i['category'] == 'food')
                      .map((i) => {
                            'key': i['key']!,
                            'emoji': i['emoji']!,
                            'label': loc('item_${i['key']}'),
                          })
                      .toList(),
                ).animate(delay: 150.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // Difficulty section
                _SectionLabel(
                  label: loc('select_difficulty'),
                  textColor: textPrimary,
                ),
                const SizedBox(height: 12),
                DifficultySelector(
                  selected: vm.difficulty,
                  options: [
                    {
                      'value': AppConstants.difficultyEasy,
                      'label': loc('difficulty_easy'),
                      'desc': loc('difficulty_easy_desc'),
                    },
                    {
                      'value': AppConstants.difficultyMedium,
                      'label': loc('difficulty_medium'),
                      'desc': loc('difficulty_medium_desc'),
                    },
                    {
                      'value': AppConstants.difficultyHard,
                      'label': loc('difficulty_hard'),
                      'desc': loc('difficulty_hard_desc'),
                    },
                  ],
                  onChanged: (v) =>
                      context.read<HomeViewModel>().setDifficulty(v),
                ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // Ingredients section
                _SectionLabel(
                  label: loc('ingredients_label'),
                  textColor: textPrimary,
                ),
                const SizedBox(height: 12),
                IngredientInput(
                  ingredients: vm.ingredients,
                  hint: loc('ingredients_hint'),
                  addLabel: loc('ingredients_add'),
                  onAdd: (v) =>
                      context.read<HomeViewModel>().addIngredient(v),
                  onRemove: (v) =>
                      context.read<HomeViewModel>().removeIngredient(v),
                ).animate(delay: 250.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // Extra notes section
                _SectionLabel(
                  label: loc('extra_notes'),
                  textColor: textPrimary,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: TextStyle(
                    fontSize: 15,
                    color: textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: loc('extra_notes_hint'),
                    filled: true,
                    fillColor: surface2,
                    hintStyle: TextStyle(color: textSecondary, fontSize: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: outline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: outline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppTheme.primaryGold, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 36),

                // Generate button
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: vm.isLoading
                      ? _LoadingButton(isDark: isDark)
                      : ElevatedButton(
                          onPressed: () => _onGenerate(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGold,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('✨', style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                loc('generate_btn'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                ).animate(delay: 350.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.3,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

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

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color textColor;

  const _SectionLabel({required this.label, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textColor,
        letterSpacing: -0.3,
      ),
    );
  }
}

class _LoadingButton extends StatelessWidget {
  final bool isDark;
  const _LoadingButton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryGold.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            context.read<LocalizationService>()('generating'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../constants/app_colors.dart';
import '../models/category_model.dart';
import '../models/pin_model.dart';
import '../widgets/animated_category_chip.dart';
import '../widgets/animated_pin_card.dart';
import '../widgets/animated_search_field.dart';
import '../widgets/glass_morphism.dart';
import 'pin_detail_screen.dart';

/// Determines the number of columns in the staggered grid based on the screen width.
int _columnCount(double width) {
  if (width < 600) return 2;
  if (width < 900) return 3;
  if (width < 1200) return 4;
  if (width < 1500) return 5;
  if (width < 1800) return 6;
  return 7;
}

/// Calculates the horizontal padding for the content based on the screen width.
double _horizontalPadding(double width) {
  if (width < 600) return 12;
  if (width < 900) return 16;
  if (width < 1200) return 24;
  return 32;
}

/// PinterestHomeTab is the main exploration screen featuring a staggered grid of pins.
/// It includes category filtering and a search functionality.
class PinterestHomeTab extends StatefulWidget {
  const PinterestHomeTab({super.key});

  @override
  State<PinterestHomeTab> createState() => _PinterestHomeTabState();
}

class _PinterestHomeTabState extends State<PinterestHomeTab>
    with TickerProviderStateMixin {
  // Data sources for pins and categories.
  final List<PinModel> _allPins = PinModel.samplePins;
  final List<CategoryModel> _categories = CategoryModel.defaults;

  // State variables for managing filters.
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  /// Updates the selected category index and triggers a rebuild to filter pins.
  void _onCategorySelected(int index) =>
      setState(() => _selectedCategoryIndex = index);

  /// Updates the search query and triggers a rebuild to filter pins.
  void _onSearch(String query) => setState(() => _searchQuery = query);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final columns = _columnCount(screenWidth);
    final hPad = _horizontalPadding(screenWidth);
    const double gap = 12; // Spacing between grid items.

    // Filter logic based on the selected category and search query.
    final selectedCategoryLabel = _categories[_selectedCategoryIndex].label;
    final filteredPins = _allPins.where((pin) {
      final matchesSearch = _searchQuery.isEmpty || 
          pin.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          pin.tags.any((t) => t.toLowerCase().contains(_searchQuery.toLowerCase()));
          
      final matchesCategory = selectedCategoryLabel == 'For You' || 
          pin.tags.contains(selectedCategoryLabel);
          
      return matchesSearch && matchesCategory;
    }).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Header section with search field and category filters.
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Column(children: [
              const SizedBox(height: 16),
              // Search field with glassmorphism effect.
              GlassMorphism(
                blur: 34,
                opacity: 0.15,
                borderRadius: BorderRadius.circular(34),
                child: AnimatedSearchField(onSearch: _onSearch),
              ),
              const SizedBox(height: 14),
              // Horizontal scrollable list of category filter chips.
              SizedBox(
                height: 64, 
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  clipBehavior: Clip.none,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: screenWidth - (hPad * 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_categories.length, (i) => Padding(
                        padding: EdgeInsets.only(
                          right: i == _categories.length - 1 ? 0 : 8,
                        ),
                        child: AnimatedCategoryChip(
                          icon: _categories[i].icon,
                          label: _categories[i].label,
                          selected: i == _selectedCategoryIndex,
                          index: i,
                          onSelected: (_) => _onCategorySelected(i),
                        ),
                      )),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
        // Staggered grid (Masonry Layout) for displaying filtered pins.
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          sliver: SliverMasonryGrid.count(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            childCount: filteredPins.length,
            itemBuilder: (context, i) {
              if (i >= filteredPins.length) return const SizedBox.shrink();
              
              final pin = filteredPins[i];
              return AnimatedPinCard(
                key: ValueKey(pin.imageUrl + i.toString()),
                pin: pin,
                index: i,
                onTap: () async {
                  // Navigate to the detail screen when a pin is tapped.
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PinDetailScreen(pin: pin),
                    ),
                  );
                  // Refresh the state if needed after returning from the detail screen.
                  if (mounted) setState(() {});
                },
              );
            },
          ),
        ),
        // Bottom spacing for aesthetic balance.
        const SliverToBoxAdapter(child: SizedBox(height: 50)),
      ],
    );
  }
}

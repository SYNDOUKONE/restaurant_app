import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_favorites_state.dart';
import './widgets/favorite_restaurant_card.dart';
import './widgets/favorites_search_bar.dart';
import './widgets/multi_select_bottom_bar.dart';
import './widgets/sort_bottom_sheet.dart';

class UserFavorites extends StatefulWidget {
  const UserFavorites({Key? key}) : super(key: key);

  @override
  State<UserFavorites> createState() => _UserFavoritesState();
}

class _UserFavoritesState extends State<UserFavorites> {
  final TextEditingController _searchController = TextEditingController();
  String _currentSortOption = 'recently_added';
  bool _isMultiSelectMode = false;
  Set<int> _selectedRestaurants = {};
  List<Map<String, dynamic>> _filteredFavorites = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _favoriteRestaurants = [
    {
      "id": 1,
      "name": "Le Petit Bistrot",
      "cuisine": "Cuisine française",
      "rating": 4.5,
      "distance": 0.8,
      "image":
          "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "15 Nov 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 5)),
      "address": "12 Rue de la Paix, Paris",
      "phone": "+33 1 42 86 87 88",
      "isAvailable": true,
    },
    {
      "id": 2,
      "name": "Sushi Zen",
      "cuisine": "Cuisine japonaise",
      "rating": 4.8,
      "distance": 1.2,
      "image":
          "https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "10 Nov 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 12)),
      "address": "45 Avenue des Champs-Élysées, Paris",
      "phone": "+33 1 45 62 33 44",
      "isAvailable": true,
    },
    {
      "id": 3,
      "name": "Trattoria Milano",
      "cuisine": "Cuisine italienne",
      "rating": 4.3,
      "distance": 2.1,
      "image":
          "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "08 Nov 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 8)),
      "address": "23 Rue Saint-Honoré, Paris",
      "phone": "+33 1 42 97 48 85",
      "isAvailable": true,
    },
    {
      "id": 4,
      "name": "Café des Arts",
      "cuisine": "Café & Brunch",
      "rating": 4.1,
      "distance": 0.5,
      "image":
          "https://images.unsplash.com/photo-1554118811-1e0d58224f24?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "12 Nov 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 3)),
      "address": "8 Place du Tertre, Montmartre",
      "phone": "+33 1 46 06 32 18",
      "isAvailable": true,
    },
    {
      "id": 5,
      "name": "El Tapas Loco",
      "cuisine": "Cuisine espagnole",
      "rating": 4.6,
      "distance": 1.8,
      "image":
          "https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "06 Nov 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 15)),
      "address": "67 Rue de Rivoli, Paris",
      "phone": "+33 1 42 33 78 90",
      "isAvailable": true,
    },
    {
      "id": 6,
      "name": "Restaurant Fermé",
      "cuisine": "Cuisine française",
      "rating": 4.2,
      "distance": 1.5,
      "image":
          "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "lastVisit": "20 Oct 2024",
      "dateAdded": DateTime.now().subtract(const Duration(days: 30)),
      "address": "15 Boulevard Saint-Germain, Paris",
      "phone": "+33 1 43 54 67 89",
      "isAvailable": false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredFavorites = List.from(_favoriteRestaurants);
    _sortFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFavorites(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFavorites = List.from(_favoriteRestaurants);
      } else {
        _filteredFavorites = _favoriteRestaurants.where((restaurant) {
          final name = (restaurant["name"] as String).toLowerCase();
          final cuisine = (restaurant["cuisine"] as String).toLowerCase();
          final searchQuery = query.toLowerCase();
          return name.contains(searchQuery) || cuisine.contains(searchQuery);
        }).toList();
      }
      _sortFavorites();
    });
  }

  void _sortFavorites() {
    setState(() {
      switch (_currentSortOption) {
        case 'alphabetical':
          _filteredFavorites.sort(
              (a, b) => (a["name"] as String).compareTo(b["name"] as String));
          break;
        case 'rating':
          _filteredFavorites.sort((a, b) =>
              (b["rating"] as double).compareTo(a["rating"] as double));
          break;
        case 'distance':
          _filteredFavorites.sort((a, b) =>
              (a["distance"] as double).compareTo(b["distance"] as double));
          break;
        case 'recently_added':
          _filteredFavorites.sort((a, b) => (b["dateAdded"] as DateTime)
              .compareTo(a["dateAdded"] as DateTime));
          break;
      }
    });
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SortBottomSheet(
        currentSortOption: _currentSortOption,
        onSortChanged: (sortOption) {
          setState(() {
            _currentSortOption = sortOption;
          });
          _sortFavorites();
        },
      ),
    );
  }

  void _toggleMultiSelectMode() {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      if (!_isMultiSelectMode) {
        _selectedRestaurants.clear();
      }
    });
  }

  void _toggleRestaurantSelection(int restaurantId) {
    setState(() {
      if (_selectedRestaurants.contains(restaurantId)) {
        _selectedRestaurants.remove(restaurantId);
      } else {
        _selectedRestaurants.add(restaurantId);
      }
    });
  }

  void _removeSelectedRestaurants() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Supprimer les favoris",
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "Êtes-vous sûr de vouloir supprimer ${_selectedRestaurants.length} restaurant${_selectedRestaurants.length > 1 ? 's' : ''} de vos favoris ?",
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Annuler",
              style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _favoriteRestaurants.removeWhere((restaurant) =>
                    _selectedRestaurants.contains(restaurant["id"]));
                _filteredFavorites.removeWhere((restaurant) =>
                    _selectedRestaurants.contains(restaurant["id"]));
                _selectedRestaurants.clear();
                _isMultiSelectMode = false;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Restaurants supprimés des favoris"),
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                ),
              );
            },
            child: Text(
              "Supprimer",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _shareSelectedRestaurants() {
    final selectedNames = _filteredFavorites
        .where((restaurant) => _selectedRestaurants.contains(restaurant["id"]))
        .map((restaurant) => restaurant["name"] as String)
        .join(", ");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Partage de: $selectedNames"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );

    setState(() {
      _selectedRestaurants.clear();
      _isMultiSelectMode = false;
    });
  }

  void _exportSelectedRestaurants() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "Export de ${_selectedRestaurants.length} restaurant${_selectedRestaurants.length > 1 ? 's' : ''} en cours..."),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );

    setState(() {
      _selectedRestaurants.clear();
      _isMultiSelectMode = false;
    });
  }

  void _removeRestaurant(int restaurantId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Supprimer des favoris",
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "Êtes-vous sûr de vouloir supprimer ce restaurant de vos favoris ?",
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Annuler",
              style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _favoriteRestaurants.removeWhere(
                    (restaurant) => restaurant["id"] == restaurantId);
                _filteredFavorites.removeWhere(
                    (restaurant) => restaurant["id"] == restaurantId);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Restaurant supprimé des favoris"),
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                ),
              );
            },
            child: Text(
              "Supprimer",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshFavorites() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Favoris synchronisés"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _navigateToRestaurantDetail(Map<String, dynamic> restaurant) {
    if (!(restaurant["isAvailable"] as bool)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Ce restaurant n'est plus disponible"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.pushNamed(context, '/restaurant-detail', arguments: restaurant);
  }

  void _navigateToRestaurantList() {
    Navigator.pushNamed(context, '/restaurant-list');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        title: Text(
          "Mes Favoris",
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        actions: [
          if (_filteredFavorites.isNotEmpty && !_isMultiSelectMode) ...[
            IconButton(
              onPressed: _showSortBottomSheet,
              icon: CustomIconWidget(
                iconName: 'sort',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
            ),
            IconButton(
              onPressed: _toggleMultiSelectMode,
              icon: CustomIconWidget(
                iconName: 'checklist',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
            ),
          ],
        ],
      ),
      body: _filteredFavorites.isEmpty && _searchController.text.isEmpty
          ? EmptyFavoritesState(onExplorePressed: _navigateToRestaurantList)
          : Column(
              children: [
                if (_filteredFavorites.isNotEmpty)
                  FavoritesSearchBar(
                    controller: _searchController,
                    onChanged: _filterFavorites,
                    onClear: () {
                      _searchController.clear();
                      _filterFavorites('');
                    },
                  ),
                if (_filteredFavorites.isEmpty &&
                    _searchController.text.isNotEmpty)
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomIconWidget(
                              iconName: 'search_off',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 64,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Aucun résultat trouvé",
                              style: AppTheme.lightTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              "Essayez avec d'autres mots-clés",
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_filteredFavorites.isNotEmpty)
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshFavorites,
                      color: AppTheme.lightTheme.colorScheme.primary,
                      child: GridView.builder(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 1.h),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 2.w,
                          mainAxisSpacing: 1.h,
                        ),
                        itemCount: _filteredFavorites.length,
                        itemBuilder: (context, index) {
                          final restaurant = _filteredFavorites[index];
                          final restaurantId = restaurant["id"] as int;
                          final isSelected =
                              _selectedRestaurants.contains(restaurantId);
                          final isAvailable = restaurant["isAvailable"] as bool;

                          return Opacity(
                            opacity: isAvailable ? 1.0 : 0.6,
                            child: Stack(
                              children: [
                                FavoriteRestaurantCard(
                                  restaurant: restaurant,
                                  onTap: () =>
                                      _navigateToRestaurantDetail(restaurant),
                                  onRemove: () =>
                                      _removeRestaurant(restaurantId),
                                  isSelected: isSelected,
                                  isMultiSelectMode: _isMultiSelectMode,
                                  onSelectionChanged: (selected) {
                                    if (selected == true) {
                                      _toggleRestaurantSelection(restaurantId);
                                    } else {
                                      _toggleRestaurantSelection(restaurantId);
                                    }
                                  },
                                ),
                                if (!isAvailable)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 2.w, vertical: 0.5.h),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "Fermé",
                                        style: AppTheme
                                            .lightTheme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: _isMultiSelectMode
          ? MultiSelectBottomBar(
              selectedCount: _selectedRestaurants.length,
              onRemoveSelected: _removeSelectedRestaurants,
              onShareList: _shareSelectedRestaurants,
              onExportList: _exportSelectedRestaurants,
              onCancel: _toggleMultiSelectMode,
            )
          : null,
    );
  }
}

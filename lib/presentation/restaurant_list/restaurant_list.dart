import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/restaurant_card_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/skeleton_card_widget.dart';
import './widgets/sort_bottom_sheet_widget.dart';

class RestaurantList extends StatefulWidget {
  const RestaurantList({Key? key}) : super(key: key);

  @override
  State<RestaurantList> createState() => _RestaurantListState();
}

class _RestaurantListState extends State<RestaurantList> {
  final ScrollController _scrollController = ScrollController();

  // Search and filter state
  String _searchQuery = '';
  List<String> _selectedCuisines = [];
  double _minPrice = 10;
  double _maxPrice = 100;
  double _selectedRating = 1;
  double _selectedDistance = 50;
  String _currentSort = 'distance';

  // Loading and data state
  bool _isLoading = false;
  bool _isLoadingMore = false;
  List<Map<String, dynamic>> _restaurants = [];
  List<Map<String, dynamic>> _filteredRestaurants = [];
  int _currentPage = 1;
  final int _itemsPerPage = 10;

  // Mock data
  final List<Map<String, dynamic>> _allRestaurants = [
    {
      "id": 1,
      "name": "Le Petit Bistrot",
      "cuisine": "Français",
      "rating": 4.5,
      "reviewCount": 127,
      "priceRange": "€€",
      "distance": 0.8,
      "isOpen": true,
      "hours": "11h00 - 22h00",
      "image":
          "https://images.pexels.com/photos/262978/pexels-photo-262978.jpeg",
      "phone": "+33 1 42 36 78 90",
      "website": "https://lepetitbistrot.fr",
      "address": "15 Rue de la Paix, 75001 Paris",
    },
    {
      "id": 2,
      "name": "Bella Vista",
      "cuisine": "Italien",
      "rating": 4.2,
      "reviewCount": 89,
      "priceRange": "€€€",
      "distance": 1.2,
      "isOpen": true,
      "hours": "12h00 - 23h00",
      "image":
          "https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg",
      "phone": "+33 1 45 67 89 12",
      "website": "https://bellavista-paris.com",
      "address": "28 Avenue des Champs-Élysées, 75008 Paris",
    },
    {
      "id": 3,
      "name": "Dragon d'Or",
      "cuisine": "Asiatique",
      "rating": 4.0,
      "reviewCount": 156,
      "priceRange": "€",
      "distance": 2.1,
      "isOpen": false,
      "hours": "18h00 - 01h00",
      "image":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg",
      "phone": "+33 1 43 25 67 89",
      "website": "https://dragondor.fr",
      "address": "42 Rue de Belleville, 75020 Paris",
    },
    {
      "id": 4,
      "name": "Casa Miguel",
      "cuisine": "Mexicain",
      "rating": 4.3,
      "reviewCount": 203,
      "priceRange": "€€",
      "distance": 1.5,
      "isOpen": true,
      "hours": "17h00 - 00h00",
      "image":
          "https://images.pexels.com/photos/461198/pexels-photo-461198.jpeg",
      "phone": "+33 1 47 89 23 45",
      "website": "https://casamiguel.fr",
      "address": "67 Boulevard Saint-Germain, 75005 Paris",
    },
    {
      "id": 5,
      "name": "Spice Garden",
      "cuisine": "Indien",
      "rating": 4.1,
      "reviewCount": 78,
      "priceRange": "€€",
      "distance": 3.2,
      "isOpen": true,
      "hours": "11h30 - 14h30, 18h00 - 23h00",
      "image":
          "https://images.pexels.com/photos/1267320/pexels-photo-1267320.jpeg",
      "phone": "+33 1 42 78 90 12",
      "website": "https://spicegarden.fr",
      "address": "89 Rue du Faubourg Saint-Antoine, 75011 Paris",
    },
    {
      "id": 6,
      "name": "Sakura Sushi",
      "cuisine": "Japonais",
      "rating": 4.7,
      "reviewCount": 245,
      "priceRange": "€€€",
      "distance": 0.6,
      "isOpen": true,
      "hours": "12h00 - 14h00, 19h00 - 22h30",
      "image":
          "https://images.pexels.com/photos/357756/pexels-photo-357756.jpeg",
      "phone": "+33 1 45 23 67 89",
      "website": "https://sakurasushi.fr",
      "address": "12 Rue Saint-Honoré, 75001 Paris",
    },
    {
      "id": 7,
      "name": "Olive & Thyme",
      "cuisine": "Méditerranéen",
      "rating": 4.4,
      "reviewCount": 134,
      "priceRange": "€€€",
      "distance": 2.8,
      "isOpen": false,
      "hours": "12h00 - 15h00, 19h00 - 23h00",
      "image":
          "https://images.pexels.com/photos/1640772/pexels-photo-1640772.jpeg",
      "phone": "+33 1 46 78 90 23",
      "website": "https://oliveandthyme.fr",
      "address": "34 Rue de Rivoli, 75004 Paris",
    },
    {
      "id": 8,
      "name": "Brooklyn Diner",
      "cuisine": "Américain",
      "rating": 3.9,
      "reviewCount": 167,
      "priceRange": "€€",
      "distance": 1.9,
      "isOpen": true,
      "hours": "11h00 - 01h00",
      "image":
          "https://images.pexels.com/photos/1639562/pexels-photo-1639562.jpeg",
      "phone": "+33 1 48 90 12 34",
      "website": "https://brooklyndiner.fr",
      "address": "56 Boulevard Haussmann, 75009 Paris",
    },
    {
      "id": 9,
      "name": "Thai Palace",
      "cuisine": "Thaï",
      "rating": 4.2,
      "reviewCount": 98,
      "priceRange": "€€",
      "distance": 2.5,
      "isOpen": true,
      "hours": "12h00 - 14h30, 18h30 - 22h30",
      "image":
          "https://images.pexels.com/photos/1640773/pexels-photo-1640773.jpeg",
      "phone": "+33 1 43 56 78 90",
      "website": "https://thaipalace.fr",
      "address": "78 Rue de la République, 75011 Paris",
    },
    {
      "id": 10,
      "name": "Golden Dragon",
      "cuisine": "Chinois",
      "rating": 3.8,
      "reviewCount": 112,
      "priceRange": "€",
      "distance": 4.1,
      "isOpen": false,
      "hours": "11h30 - 15h00, 18h00 - 23h30",
      "image":
          "https://images.pexels.com/photos/1640774/pexels-photo-1640774.jpeg",
      "phone": "+33 1 42 34 56 78",
      "website": "https://goldendragon.fr",
      "address": "123 Avenue de la République, 75011 Paris",
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreData();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _restaurants = _allRestaurants.take(_itemsPerPage).toList();
      _isLoading = false;
      _currentPage = 1;
    });

    _applyFiltersAndSort();
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore || _restaurants.length >= _allRestaurants.length) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));

    final nextPage = _currentPage + 1;
    final startIndex = _currentPage * _itemsPerPage;
    final endIndex =
        (startIndex + _itemsPerPage).clamp(0, _allRestaurants.length);

    if (startIndex < _allRestaurants.length) {
      setState(() {
        _restaurants.addAll(_allRestaurants.sublist(startIndex, endIndex));
        _currentPage = nextPage;
        _isLoadingMore = false;
      });

      _applyFiltersAndSort();
    } else {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshData() async {
    HapticFeedback.mediumImpact();

    setState(() {
      _restaurants.clear();
      _filteredRestaurants.clear();
      _currentPage = 1;
    });

    await _loadInitialData();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(_restaurants);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((restaurant) {
        final name = (restaurant["name"] as String).toLowerCase();
        final cuisine = (restaurant["cuisine"] as String).toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || cuisine.contains(query);
      }).toList();
    }

    // Apply cuisine filter
    if (_selectedCuisines.isNotEmpty) {
      filtered = filtered.where((restaurant) {
        return _selectedCuisines.contains(restaurant["cuisine"]);
      }).toList();
    }

    // Apply price filter
    filtered = filtered.where((restaurant) {
      final priceRange = restaurant["priceRange"] as String;
      final priceValue = priceRange.length * 20.0; // € = 20, €€ = 40, €€€ = 60
      return priceValue >= _minPrice && priceValue <= _maxPrice;
    }).toList();

    // Apply rating filter
    filtered = filtered.where((restaurant) {
      return (restaurant["rating"] as double) >= _selectedRating;
    }).toList();

    // Apply distance filter
    filtered = filtered.where((restaurant) {
      return (restaurant["distance"] as double) <= _selectedDistance;
    }).toList();

    // Apply sorting
    switch (_currentSort) {
      case 'distance':
        filtered.sort((a, b) =>
            (a["distance"] as double).compareTo(b["distance"] as double));
        break;
      case 'rating':
        filtered.sort(
            (a, b) => (b["rating"] as double).compareTo(a["rating"] as double));
        break;
      case 'price_low':
        filtered.sort((a, b) {
          final priceA = (a["priceRange"] as String).length;
          final priceB = (b["priceRange"] as String).length;
          return priceA.compareTo(priceB);
        });
        break;
      case 'price_high':
        filtered.sort((a, b) {
          final priceA = (a["priceRange"] as String).length;
          final priceB = (b["priceRange"] as String).length;
          return priceB.compareTo(priceA);
        });
        break;
      case 'alphabetical':
        filtered.sort(
            (a, b) => (a["name"] as String).compareTo(b["name"] as String));
        break;
      case 'newest':
        filtered.sort((a, b) => (b["id"] as int).compareTo(a["id"] as int));
        break;
    }

    setState(() {
      _filteredRestaurants = filtered;
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        selectedCuisines: _selectedCuisines,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        selectedRating: _selectedRating,
        selectedDistance: _selectedDistance,
        onApplyFilters: (cuisines, minPrice, maxPrice, rating, distance) {
          setState(() {
            _selectedCuisines = cuisines;
            _minPrice = minPrice;
            _maxPrice = maxPrice;
            _selectedRating = rating;
            _selectedDistance = distance;
          });
          _applyFiltersAndSort();
        },
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SortBottomSheetWidget(
        currentSortOption: _currentSort,
        onSortSelected: (sortOption) {
          setState(() {
            _currentSort = sortOption;
          });
          _applyFiltersAndSort();
        },
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
      _searchQuery = '';
      _selectedCuisines.clear();
      _minPrice = 10;
      _maxPrice = 100;
      _selectedRating = 1;
      _selectedDistance = 50;
      _currentSort = 'distance';
    });
    _applyFiltersAndSort();
  }

  void _onRestaurantTap(Map<String, dynamic> restaurant) {
    Navigator.pushNamed(context, '/restaurant-detail', arguments: restaurant);
  }

  void _onFavoriteTap(Map<String, dynamic> restaurant) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${restaurant["name"]} ajouté aux favoris"),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: "Voir",
          onPressed: () {
            Navigator.pushNamed(context, '/user-favorites');
          },
        ),
      ),
    );
  }

  void _onShareTap(Map<String, dynamic> restaurant) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Partage de ${restaurant["name"]}"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onCallTap(Map<String, dynamic> restaurant) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Appel vers ${restaurant["name"]}"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Restaurants",
          style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/user-favorites');
            },
            icon: CustomIconWidget(
              iconName: 'favorite',
              size: 24,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            searchQuery: _searchQuery,
            onSearchChanged: _onSearchChanged,
            onFilterTap: _showFilterBottomSheet,
            onSortTap: _showSortBottomSheet,
          ),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        itemCount: 5,
        itemBuilder: (context, index) => const SkeletonCardWidget(),
      );
    }

    if (_filteredRestaurants.isEmpty) {
      return EmptyStateWidget(onClearFilters: _clearAllFilters);
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        itemCount: _filteredRestaurants.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _filteredRestaurants.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final restaurant = _filteredRestaurants[index];
          return RestaurantCardWidget(
            restaurant: restaurant,
            onTap: () => _onRestaurantTap(restaurant),
            onFavorite: () => _onFavoriteTap(restaurant),
            onShare: () => _onShareTap(restaurant),
            onCall: () => _onCallTap(restaurant),
          );
        },
      ),
    );
  }
}

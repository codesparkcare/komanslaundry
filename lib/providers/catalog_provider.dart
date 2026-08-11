import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class CatalogProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  String _selectedCategoryId = 'all';
  String _searchQuery = '';

  CatalogProvider() {
    _initSeedData();
  }

  List<CategoryModel> get categories => _categories;
  List<ProductModel> get products => _products;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  List<ProductModel> get filteredProducts {
    return _products.where((prod) {
      final matchesCategory = _selectedCategoryId == 'all' || prod.categoryId == _selectedCategoryId;
      final matchesSearch = _searchQuery.isEmpty || prod.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<ProductModel> get popularProducts => _products.where((p) => p.isPopular).toList();

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Admin Actions
  void addCategory(CategoryModel category) {
    _categories.add(category);
    notifyListeners();
  }

  void updateCategory(CategoryModel updated) {
    final index = _categories.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _categories[index] = updated;
      notifyListeners();
    }
  }

  void addProduct(ProductModel product) {
    _products.add(product);
    _updateCategoryItemCounts();
    notifyListeners();
  }

  void updateProduct(ProductModel updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _products[index] = updated;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    _updateCategoryItemCounts();
    notifyListeners();
  }

  void _updateCategoryItemCounts() {
    for (var cat in _categories) {
      final count = _products.where((p) => p.categoryId == cat.id).length;
      final idx = _categories.indexWhere((c) => c.id == cat.id);
      if (idx != -1) {
        _categories[idx] = CategoryModel(
          id: cat.id,
          title: cat.title,
          icon: cat.icon,
          imageUrl: cat.imageUrl,
          description: cat.description,
          itemCount: count,
          isActive: cat.isActive,
        );
      }
    }
  }

  void _initSeedData() {
    _categories = [
      CategoryModel(
        id: 'mens',
        title: 'Mens Wear',
        icon: 'checkroom',
        imageUrl: 'https://images.unsplash.com/photo-1617137984095-74e4e5e3613f?auto=format&fit=crop&w=400&q=80',
        description: 'Shirts, Trousers, Suits, Jackets & Formal wear',
        itemCount: 5,
      ),
      CategoryModel(
        id: 'womens',
        title: 'Womens Wear',
        icon: 'woman',
        imageUrl: 'https://images.unsplash.com/photo-1567401893414-76b7b1e5a7a5?auto=format&fit=crop&w=400&q=80',
        description: 'Dresses, Sarees, Blouses, Tops & Gowns',
        itemCount: 4,
      ),
      CategoryModel(
        id: 'kids',
        title: 'Kids Wear',
        icon: 'child_care',
        imageUrl: 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=400&q=80',
        description: 'Kids T-Shirts, Uniforms, Frocks & Sleepwear',
        itemCount: 3,
      ),
      CategoryModel(
        id: 'household',
        title: 'Bedding & Home',
        icon: 'bed',
        imageUrl: 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=400&q=80',
        description: 'Bedsheets, Curtains, Blankets & Towels',
        itemCount: 3,
      ),
      CategoryModel(
        id: 'shoes',
        title: 'Shoes & Bags',
        icon: 'roller_skating',
        imageUrl: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=400&q=80',
        description: 'Sneakers, Formal Shoes, Handbags & Leather Goods',
        itemCount: 2,
      ),
    ];

    _products = [
      ProductModel(
        id: 'p1',
        title: 'Formal Cotton Shirt',
        categoryId: 'mens',
        imageUrl: 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 2.50,
        washIronPrice: 3.50,
        steamIronPrice: 1.50,
        dryCleanPrice: 5.00,
        description: 'Crisp washing, starch treatment, and wrinkle-free ironing.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p2',
        title: 'Denim Jeans / Trousers',
        categoryId: 'mens',
        imageUrl: 'https://images.unsplash.com/photo-1542272604-780c96856592?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 3.00,
        washIronPrice: 4.00,
        steamIronPrice: 2.00,
        dryCleanPrice: 6.00,
        description: 'Deep stain removal, fabric protection wash.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p3',
        title: '2-Piece Men Suit',
        categoryId: 'mens',
        imageUrl: 'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 8.00,
        washIronPrice: 10.00,
        steamIronPrice: 4.50,
        dryCleanPrice: 14.99,
        description: 'Gentle dry cleaning, steam pressing, and suit hanger included.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p4',
        title: 'Winter Jacket / Coat',
        categoryId: 'mens',
        imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 7.00,
        washIronPrice: 9.00,
        steamIronPrice: 4.00,
        dryCleanPrice: 12.50,
        description: 'Heavy fabric dry clean with anti-odor conditioning.',
        isPopular: false,
      ),
      ProductModel(
        id: 'p5',
        title: 'Casual Polo T-Shirt',
        categoryId: 'mens',
        imageUrl: 'https://images.unsplash.com/photo-1586363104862-3a5e2ab60d99?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 2.00,
        washIronPrice: 2.80,
        steamIronPrice: 1.20,
        dryCleanPrice: 4.00,
        description: 'Color-lock wash and soft steam press.',
        isPopular: false,
      ),
      ProductModel(
        id: 'p6',
        title: 'Designer Evening Dress',
        categoryId: 'womens',
        imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 6.00,
        washIronPrice: 8.00,
        steamIronPrice: 3.50,
        dryCleanPrice: 12.00,
        description: 'Delicate hand care wash or premium solvent dry cleaning.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p7',
        title: 'Silk Saree / Heavy Gown',
        categoryId: 'womens',
        imageUrl: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 7.50,
        washIronPrice: 9.50,
        steamIronPrice: 4.00,
        dryCleanPrice: 15.00,
        description: 'Specialized silk preservation wash & delicate press.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p8',
        title: 'Ladies Top / Blouse',
        categoryId: 'womens',
        imageUrl: 'https://images.unsplash.com/photo-1564257631407-4deb1f99d992?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 2.20,
        washIronPrice: 3.00,
        steamIronPrice: 1.30,
        dryCleanPrice: 4.50,
        description: 'Gentle cycle wash and soft steam ironing.',
        isPopular: false,
      ),
      ProductModel(
        id: 'p9',
        title: 'Kids School Uniform',
        categoryId: 'kids',
        imageUrl: 'https://images.unsplash.com/photo-1503944583220-79d8926ad5e2?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 1.80,
        washIronPrice: 2.50,
        steamIronPrice: 1.00,
        dryCleanPrice: 3.50,
        description: 'Hygienic anti-bacterial wash for kids daily clothing.',
        isPopular: false,
      ),
      ProductModel(
        id: 'p10',
        title: 'King Size Blanket / Comforter',
        categoryId: 'household',
        imageUrl: 'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 10.00,
        washIronPrice: 12.00,
        steamIronPrice: 5.00,
        dryCleanPrice: 18.00,
        description: 'Deep drum wash, duvet sanitization & dust mite removal.',
        isPopular: true,
      ),
      ProductModel(
        id: 'p11',
        title: 'Leather Sneakers Deep Clean',
        categoryId: 'shoes',
        imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=400&q=80',
        washFoldPrice: 9.00,
        washIronPrice: 11.00,
        steamIronPrice: 4.00,
        dryCleanPrice: 14.00,
        description: 'Upper foam scrubbing, sole restoration & deodorizing.',
        isPopular: true,
      ),
    ];
  }
}

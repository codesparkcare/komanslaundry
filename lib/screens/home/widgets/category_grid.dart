import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../models/category_model.dart';
import '../../../providers/catalog_provider.dart';

class CategoryGrid extends StatelessWidget {
  final Function(String categoryId) onCategorySelect;

  const CategoryGrid({super.key, required this.onCategorySelect});

  @override
  Widget build(BuildContext context) {
    final catalog = Provider.of<CatalogProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => onCategorySelect('all'),
              child: const Text(
                'View All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: catalog.categories.length,
            itemBuilder: (context, index) {
              final cat = catalog.categories[index];
              return GestureDetector(
                onTap: () => onCategorySelect(cat.id),
                child: Container(
                  width: 90,
                  margin: const EdgeInsets.only(right: 14),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            children: [
                              Image.network(
                                cat.imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: AppColors.primary.withOpacity(0.1),
                                  child: const Icon(
                                    Icons.dry_cleaning,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                ),
                              ),
                              Container(
                                color: Colors.black.withOpacity(0.15),
                              ),
                              Center(
                                child: _getCategoryIcon(cat.icon),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _getCategoryIcon(String iconName) {
    IconData iconData = Icons.checkroom;
    if (iconName == 'woman') iconData = Icons.woman;
    if (iconName == 'child_care') iconData = Icons.child_care;
    if (iconName == 'bed') iconData = Icons.bed;
    if (iconName == 'roller_skating') iconData = Icons.roller_skating;

    return Icon(
      iconData,
      color: Colors.white,
      size: 26,
    );
  }
}

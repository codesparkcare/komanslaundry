import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/custom_button.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  void _showAddEditProductDialog(BuildContext context, {ProductModel? product}) {
    final catalog = Provider.of<CatalogProvider>(context, listen: false);

    final titleController = TextEditingController(text: product?.title ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final washFoldController = TextEditingController(text: product?.washFoldPrice.toString() ?? '2.50');
    final washIronController = TextEditingController(text: product?.washIronPrice.toString() ?? '3.50');
    final steamIronController = TextEditingController(text: product?.steamIronPrice.toString() ?? '1.50');
    final dryCleanController = TextEditingController(text: product?.dryCleanPrice.toString() ?? '6.00');
    final imageController = TextEditingController(text: product?.imageUrl ?? 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?auto=format&fit=crop&w=400&q=80');

    String selectedCategoryId = product?.categoryId ?? (catalog.categories.isNotEmpty ? catalog.categories.first.id : 'mens');
    bool isPopular = product?.isPopular ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(product == null ? 'Add New Product' : 'Edit Product & Pricing'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Product Name'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: catalog.categories.map((cat) {
                        return DropdownMenuItem(value: cat.id, child: Text(cat.title));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedCategoryId = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: washFoldController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Wash & Fold (\$)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: washIronController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Wash & Iron (\$)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: steamIronController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Steam Iron (\$)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: dryCleanController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Dry Clean (\$)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(labelText: 'Image URL'),
                    ),
                    CheckboxListTile(
                      title: const Text('Popular Item Banner'),
                      value: isPopular,
                      onChanged: (val) => setModalState(() => isPopular = val ?? false),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) return;

                    final newProd = ProductModel(
                      id: product?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleController.text.trim(),
                      categoryId: selectedCategoryId,
                      imageUrl: imageController.text.trim(),
                      washFoldPrice: double.tryParse(washFoldController.text.trim()) ?? 2.5,
                      washIronPrice: double.tryParse(washIronController.text.trim()) ?? 3.5,
                      steamIronPrice: double.tryParse(steamIronController.text.trim()) ?? 1.5,
                      dryCleanPrice: double.tryParse(dryCleanController.text.trim()) ?? 6.0,
                      description: descController.text.trim(),
                      isPopular: isPopular,
                    );

                    if (product == null) {
                      catalog.addProduct(newProd);
                    } else {
                      catalog.updateProduct(newProd);
                    }

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Product "${newProd.title}" saved!'), backgroundColor: AppColors.success),
                    );
                  },
                  child: const Text('Save Item'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = Provider.of<CatalogProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Products & Pricing Manager',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditProductDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: catalog.products.length,
        itemBuilder: (context, index) {
          final prod = catalog.products[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    prod.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[200],
                      child: const Icon(Icons.dry_cleaning, color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prod.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Category: ${prod.categoryId}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        'WF: \$${prod.washFoldPrice} | WI: \$${prod.washIronPrice} | SI: \$${prod.steamIronPrice} | DC: \$${prod.dryCleanPrice}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                  onPressed: () => _showAddEditProductDialog(context, product: prod),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                  onPressed: () {
                    catalog.deleteProduct(prod.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/grocery_list_provider.dart';
import '../models/grocery_item.dart';

class GroceryListScreen extends StatelessWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery List'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_checked',
                child: Text('Clear Checked Items'),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Text('Clear All Items'),
              ),
            ],
            onSelected: (value) {
              final provider = Provider.of<GroceryListProvider>(
                context,
                listen: false,
              );

              if (value == 'clear_checked') {
                _showConfirmDialog(
                  context,
                  'Clear Checked Items',
                  'Remove all checked items from the list?',
                  () => provider.clearCheckedItems(),
                );
              } else if (value == 'clear_all') {
                _showConfirmDialog(
                  context,
                  'Clear All Items',
                  'Remove all items from the grocery list?',
                  () => provider.clearList(),
                );
              }
            },
          ),
        ],
      ),
      body: Consumer<GroceryListProvider>(
        builder: (context, groceryProvider, child) {
          if (groceryProvider.items.isEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            children: [
              _buildProgress(context, groceryProvider),
              Expanded(
                child: _buildGroceryList(context, groceryProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Your grocery list is empty',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add items or generate from meal plan',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(BuildContext context, GroceryListProvider provider) {
    final total = provider.totalItems;
    final checked = provider.checkedItems;
    final progress = total > 0 ? checked / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '$checked / $total items',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildGroceryList(
    BuildContext context,
    GroceryListProvider provider,
  ) {
    final categories = GroceryCategory.values;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final items = provider.getItemsByCategory(category);

        if (items.isEmpty) return const SizedBox.shrink();

        return _buildCategorySection(context, category, items, provider);
      },
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    GroceryCategory category,
    List<GroceryItem> items,
    GroceryListProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            category.displayName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
          ),
        ),
        ...items.map((item) => _buildGroceryItem(context, item, provider)),
        const Divider(height: 24),
      ],
    );
  }

  Widget _buildGroceryItem(
    BuildContext context,
    GroceryItem item,
    GroceryListProvider provider,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) {
        return Opacity(
          opacity: item.isChecked ? 0.5 : 1.0,
          child: child,
        );
      },
      child: Dismissible(
        key: Key(item.id),
        background: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          provider.removeItem(item.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${item.name} removed'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () {
                  provider.addItem(item);
                },
              ),
            ),
          );
        },
        child: CheckboxListTile(
          title: Text(
            item.name,
            style: TextStyle(
              decoration: item.isChecked
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
          subtitle: item.quantity.isNotEmpty ? Text(item.quantity) : null,
          value: item.isChecked,
          onChanged: (value) {
            provider.toggleItem(item);
          },
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    GroceryCategory selectedCategory = GroceryCategory.other;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Item'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      hintText: 'e.g., Chicken breast',
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity (optional)',
                      hintText: 'e.g., 2 lbs',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<GroceryCategory>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    items: GroceryCategory.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final provider = Provider.of<GroceryListProvider>(
                        context,
                        listen: false,
                      );
                      provider.addCustomItem(
                        name,
                        quantityController.text.trim(),
                        selectedCategory,
                      );
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String title,
    String message,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                onConfirm();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}

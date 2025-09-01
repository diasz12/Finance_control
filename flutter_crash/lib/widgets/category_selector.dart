import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/finance_service.dart';

class CategorySelector extends StatelessWidget {
  final String? selectedCategoryId;
  final ValueChanged<String> onCategorySelected;

  const CategorySelector({
    super.key,
    this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = FinanceService().categories;
    final selectedCategory = selectedCategoryId != null
        ? FinanceService().getCategoryById(selectedCategoryId!)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Categoria',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ExpansionTile(
            title: Row(
              children: [
                if (selectedCategory != null) ...[
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Color(selectedCategory.color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _getIconData(selectedCategory.icon),
                      color: Color(selectedCategory.color),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    selectedCategory.name,
                    style: const TextStyle(fontSize: 16),
                  ),
                ] else ...[
                  Icon(Icons.category, color: Colors.grey[600]),
                  const SizedBox(width: 12),
                  Text(
                    'Selecione uma categoria',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ],
            ),
            children: [
              Container(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = selectedCategoryId == category.id;

                    return ListTile(
                      leading: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(category.color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getIconData(category.icon),
                          color: Color(category.color),
                          size: 20,
                        ),
                      ),
                      title: Text(category.name),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                                             onTap: () {
                         onCategorySelected(category.id);
                       },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 8),
                  child: TextButton.icon(
                    onPressed: () => _openAddCategoryDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar categoria'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'movie':
        return Icons.movie;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'more_horiz':
        return Icons.more_horiz;
      default:
        return Icons.attach_money;
    }
  }

  void _openAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedIcon = 'more_horiz';
    int selectedColor = 0xFF607D8B;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Nova categoria'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome da categoria',
                      prefixIcon: Icon(Icons.edit),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedIcon,
                    items: const [
                      DropdownMenuItem(value: 'restaurant', child: Text('Alimentação')),
                      DropdownMenuItem(value: 'directions_car', child: Text('Transporte')),
                      DropdownMenuItem(value: 'movie', child: Text('Lazer')),
                      DropdownMenuItem(value: 'local_hospital', child: Text('Saúde')),
                      DropdownMenuItem(value: 'school', child: Text('Educação')),
                      DropdownMenuItem(value: 'more_horiz', child: Text('Outros')),
                    ],
                    onChanged: (v) => setState(() => selectedIcon = v ?? 'more_horiz'),
                    decoration: const InputDecoration(
                      labelText: 'Ícone',
                      prefixIcon: Icon(Icons.apps),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedColor,
                    items: const [
                      DropdownMenuItem(value: 0xFFFF9800, child: Text('Laranja')),
                      DropdownMenuItem(value: 0xFF2196F3, child: Text('Azul')),
                      DropdownMenuItem(value: 0xFF9C27B0, child: Text('Roxo')),
                      DropdownMenuItem(value: 0xFF4CAF50, child: Text('Verde')),
                      DropdownMenuItem(value: 0xFF607D8B, child: Text('Cinza')),
                      DropdownMenuItem(value: 0xFF795548, child: Text('Marrom')),
                    ],
                    onChanged: (v) => setState(() => selectedColor = v ?? 0xFF607D8B),
                    decoration: const InputDecoration(
                      labelText: 'Cor',
                      prefixIcon: Icon(Icons.color_lens),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    final newCategory = ExpenseCategory(
                      name: name,
                      icon: selectedIcon,
                      color: selectedColor,
                      isDefault: false,
                    );
                    await FinanceService().addCategory(newCategory);
                    // Atualiza seleção e força rebuild do pai
                    onCategorySelected(newCategory.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
} 
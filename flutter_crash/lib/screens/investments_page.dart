import 'package:flutter/material.dart';
import 'package:flutter_crash/models/investment.dart';
import 'package:flutter_crash/services/investment_service.dart';

class InvestmentsPage extends StatefulWidget {
  const InvestmentsPage({super.key});

  @override
  State<InvestmentsPage> createState() => _InvestmentsPageState();
}

class _InvestmentsPageState extends State<InvestmentsPage> {
  final InvestmentService _service = InvestmentService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String? _selectedCategoryId;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Tabs
                        Row(
                          children: [
                            Expanded(
                              child: _buildTabButton('Novo Investimento', 0, Icons.add),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTabButton('Histórico', 1, Icons.history),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Tab content
                        Expanded(
                          child: IndexedStack(
                            index: _currentTabIndex,
                            children: [
                              _buildNewInvestmentTab(context),
                              _buildHistoryTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const Expanded(
            child: Text(
              'Investimentos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            tooltip: 'Inserir Saldo de Investimentos',
            onPressed: _openAddBalanceDialog,
            icon: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
          )
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
    final totalInvested = _service.investments
        .fold<double>(0, (sum, i) => sum + i.amount);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saldo Total', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(
            'R\$ ${totalInvested.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final categories = _service.categories;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Valor do investimento',
              prefixIcon: Icon(Icons.trending_up),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Informe um valor';
              final parsed = double.tryParse(v.replaceAll(',', '.'));
              if (parsed == null) return 'Valor inválido';
              if (parsed <= 0) return 'Deve ser maior que zero';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descController,
            decoration: const InputDecoration(
              labelText: 'Descrição',
              prefixIcon: Icon(Icons.description),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a descrição' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategoryId,
            items: [
              for (final c in categories)
                DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Color(c.color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(_mapIcon(c.icon), color: Color(c.color), size: 14),
                      ),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ],
                  ),
                )
            ],
            onChanged: (v) => setState(() => _selectedCategoryId = v),
            decoration: const InputDecoration(
              labelText: 'Categoria',
              prefixIcon: Icon(Icons.category),
            ),
            validator: (v) => v == null ? 'Selecione a categoria' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _openAddInvestmentCategoryDialog,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar categoria'),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _saveInvestment,
            icon: const Icon(Icons.save),
            label: const Text('Inserir investimento'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryList() {
    final items = _service.investments;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insights, color: Colors.grey.shade400, size: 56),
            const SizedBox(height: 8),
            Text('Nenhum investimento cadastrado', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final inv = items[index];
        final cat = _service.getCategoryById(inv.categoryId);
        return ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Color(cat?.color ?? 0xFF607D8B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_mapIcon(cat?.icon ?? 'savings'), color: Color(cat?.color ?? 0xFF607D8B)),
          ),
          title: Text(inv.description),
          subtitle: Text('${inv.date.day.toString().padLeft(2, '0')}/'
              '${inv.date.month.toString().padLeft(2, '0')}/${inv.date.year}'),
          trailing: Text('R\$ ${inv.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        );
      },
    );
  }

  Widget _buildNewInvestmentTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBalanceCard(context),
          const SizedBox(height: 16),
          _buildForm(context),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pequeno resumo do total investido
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              const Icon(Icons.summarize, size: 20),
              const SizedBox(width: 8),
              Text(
                'Total investido: R\$ ${_service.investments
                        .fold<double>(0, (sum, i) => sum + i.amount)
                        .toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _buildSummaryList()),
      ],
    );
  }

  Widget _buildTabButton(String title, int index, IconData icon) {
    final bool isSelected = _currentTabIndex == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _currentTabIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveInvestment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    final inv = Investment(
      description: _descController.text.trim(),
      amount: amount,
      categoryId: _selectedCategoryId!,
    );
    await _service.addInvestment(inv);
    if (mounted) {
      _amountController.clear();
      _descController.clear();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Investimento salvo'), backgroundColor: Colors.green),
      );
    }
  }

  void _openAddBalanceDialog() {
    final controller = TextEditingController(text: _service.balance.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Inserir Saldo (Investimentos)'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Novo saldo',
            prefixIcon: Icon(Icons.account_balance),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton.icon(
            onPressed: () async {
              final v = double.tryParse(controller.text.replaceAll(',', '.'));
              if (v == null || v < 0) return;
              await _service.updateBalance(v);
              if (mounted) {
                setState(() {});
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saldo atualizado'), backgroundColor: Colors.green),
                );
              }
            },
            icon: const Icon(Icons.check),
            label: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  IconData _mapIcon(String icon) {
    switch (icon) {
      case 'savings':
        return Icons.savings;
      case 'stacked_line_chart':
        return Icons.stacked_line_chart;
      case 'pie_chart':
        return Icons.pie_chart;
      case 'currency_bitcoin':
        return Icons.currency_bitcoin;
      default:
        return Icons.insights;
    }
  }

  void _openAddInvestmentCategoryDialog() {
    final nameController = TextEditingController();
    String selectedIcon = 'savings';
    int selectedColor = 0xFF4CAF50;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Nova categoria de investimento'),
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
                    DropdownMenuItem(value: 'savings', child: Text('Renda Fixa')),
                    DropdownMenuItem(value: 'stacked_line_chart', child: Text('Ações')),
                    DropdownMenuItem(value: 'pie_chart', child: Text('Fundos')),
                    DropdownMenuItem(value: 'currency_bitcoin', child: Text('Cripto')),
                  ],
                  onChanged: (v) => setStateDialog(() => selectedIcon = v ?? 'savings'),
                  decoration: const InputDecoration(
                    labelText: 'Ícone',
                    prefixIcon: Icon(Icons.apps),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: selectedColor,
                  items: const [
                    DropdownMenuItem(value: 0xFF4CAF50, child: Text('Verde')),
                    DropdownMenuItem(value: 0xFF2196F3, child: Text('Azul')),
                    DropdownMenuItem(value: 0xFF9C27B0, child: Text('Roxo')),
                    DropdownMenuItem(value: 0xFFFF9800, child: Text('Laranja')),
                  ],
                  onChanged: (v) => setStateDialog(() => selectedColor = v ?? 0xFF4CAF50),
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
                  final cat = InvestmentCategory(
                    name: name,
                    icon: selectedIcon,
                    color: selectedColor,
                  );
                  await _service.addCategory(cat);
                  if (!mounted) return;
                  setState(() {
                    _selectedCategoryId = cat.id;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Categoria adicionada'), backgroundColor: Colors.green),
                  );
                },
                icon: const Icon(Icons.check),
                label: const Text('Salvar'),
              ),
            ],
          );
        },
      ),
    );
  }
}



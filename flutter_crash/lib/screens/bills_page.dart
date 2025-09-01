import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_crash/models/bill.dart';
import 'package:flutter_crash/services/bill_service.dart';
import 'package:flutter_crash/screens/add_bill_modal.dart';

class BillsPage extends StatefulWidget {
  const BillsPage({super.key});

  @override
  State<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends State<BillsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  BillsData _billsData = BillsData(bills: []);
  bool _isLoading = true;
  
  final List<String> _months = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 12,
      vsync: this,
      initialIndex: DateTime.now().month - 1,
    );
    _loadBills();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBills() async {
    setState(() => _isLoading = true);
    try {
      final billsData = await BillService.loadBills();
      if (mounted) {
        setState(() {
          _billsData = billsData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar contas: $e')),
        );
      }
    }
  }

  Future<void> _addBill() async {
    final result = await showModalBottomSheet<Bill>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddBillModal(),
    );

    if (result != null) {
      await BillService.addBill(result);
      await _loadBills();
    }
  }

  Future<void> _toggleBillPaid(String billId) async {
    await BillService.toggleBillPaid(billId);
    await _loadBills();
  }

  Future<void> _deleteBill(String billId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Conta'),
        content: const Text('Tem certeza que deseja excluir esta conta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await BillService.deleteBill(billId);
      await _loadBills();
    }
  }

  Color _getStatusColor(Bill bill) {
    if (bill.isPaid) return Colors.green;
    if (bill.isNearDue) return Colors.orange;
    if (bill.status == BillStatus.overdue) return Colors.red;
    return Colors.blue;
  }

  String _getStatusText(Bill bill) {
    if (bill.isPaid) return 'Paga';
    if (bill.status == BillStatus.overdue) return 'Vencida';
    if (bill.isNearDue) return 'Próxima de vencer';
    return 'Pendente';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contas a Pagar'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Abas dos meses
                Container(
                  color: Theme.of(context).colorScheme.primary,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    indicatorColor: Colors.white,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white70,
                    tabs: _months.map((month) => Tab(text: month)).toList(),
                  ),
                ),
                
                // Resumo de despesas
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.receipt_long,
                          title: 'Total',
                          value: _billsData.totalBills.toString(),
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.pending_actions,
                          title: 'Pendentes',
                          value: _billsData.pendingBills.toString(),
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.check_circle,
                          title: 'Pagas',
                          value: _billsData.paidBills.toString(),
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Lista de contas
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: List.generate(12, (index) {
                      final year = DateTime.now().year;
                      final month = index + 1;
                      final bills = _billsData.getBillsForMonth(year, month);
                      
                      if (bills.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Nenhuma conta para ${_months[index]}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: bills.length,
                        itemBuilder: (context, billIndex) {
                          final bill = bills[billIndex];
                          return _BillCard(
                            bill: bill,
                            onTogglePaid: () => _toggleBillPaid(bill.id),
                            onDelete: () => _deleteBill(bill.id),
                            statusColor: _getStatusColor(bill),
                            statusText: _getStatusText(bill),
                          );
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBill,
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final Bill bill;
  final VoidCallback onTogglePaid;
  final VoidCallback onDelete;
  final Color statusColor;
  final String statusText;

  const _BillCard({
    required this.bill,
    required this.onTogglePaid,
    required this.onDelete,
    required this.statusColor,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Checkbox(
          value: bill.isPaid,
          onChanged: (_) => onTogglePaid(),
          shape: const CircleBorder(),
          activeColor: Colors.green,
        ),
        title: Text(
          bill.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            decoration: bill.isPaid ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Vence em: ${DateFormat('dd/MM/yyyy').format(bill.dueDate)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

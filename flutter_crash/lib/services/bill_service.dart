import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_crash/models/bill.dart';

class BillService {
  static const String _billsKey = 'bills_data';
  
  static Future<BillsData> loadBills() async {
    final prefs = await SharedPreferences.getInstance();
    final billsJson = prefs.getString(_billsKey);
    
    if (billsJson != null) {
      try {
        final json = jsonDecode(billsJson);
        return BillsData.fromJson(json);
      } catch (e) {
        debugPrint('Erro ao carregar contas: $e');
      }
    }
    
    return BillsData(bills: []);
  }
  
  static Future<void> saveBills(BillsData billsData) async {
    final prefs = await SharedPreferences.getInstance();
    final billsJson = jsonEncode(billsData.toJson());
    await prefs.setString(_billsKey, billsJson);
  }
  
  static Future<void> addBill(Bill bill) async {
    final billsData = await loadBills();
    final updatedBills = [...billsData.bills, bill];
    final updatedBillsData = BillsData(bills: updatedBills);
    await saveBills(updatedBillsData);
  }
  
  static Future<void> updateBill(Bill updatedBill) async {
    final billsData = await loadBills();
    final updatedBills = billsData.bills.map((bill) {
      return bill.id == updatedBill.id ? updatedBill : bill;
    }).toList();
    final updatedBillsData = BillsData(bills: updatedBills);
    await saveBills(updatedBillsData);
  }
  
  static Future<void> deleteBill(String billId) async {
    final billsData = await loadBills();
    final updatedBills = billsData.bills.where((bill) => bill.id != billId).toList();
    final updatedBillsData = BillsData(bills: updatedBills);
    await saveBills(updatedBillsData);
  }
  
  static Future<void> toggleBillPaid(String billId) async {
    final billsData = await loadBills();
    final bill = billsData.bills.firstWhere((bill) => bill.id == billId);
    final updatedBill = bill.copyWith(
      isPaid: !bill.isPaid,
      paidDate: !bill.isPaid ? DateTime.now() : null,
    );
    await updateBill(updatedBill);
  }
}

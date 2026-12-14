import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/app_data.dart';

class BillProvider extends ChangeNotifier {
  final Uuid _uuid = const Uuid();

  List<Person> _members = [];
  List<Person> get members => _members;

  String _title = '';
  List<BillItem> _items = [];
  double _taxPercent = 0;
  double _servicePercent = 0;
  double _otherFees = 0;
  double _discountAmount = 0;
  String? _paidBy;

  String get title => _title;
  List<BillItem> get items => _items;
  double get taxPercent => _taxPercent;
  double get servicePercent => _servicePercent;
  double get otherFees => _otherFees;
  double get discountAmount => _discountAmount;
  String? get paidBy => _paidBy;

  double get subtotal => _items.fold(0, (s, i) => s + i.subtotal);
  double get taxAmount => subtotal * _taxPercent / 100;
  double get serviceAmount => subtotal * _servicePercent / 100;
  
  double get grandTotal => subtotal - _discountAmount + taxAmount + serviceAmount + _otherFees;

  void addMember(String name, String emoji) {
    _members.add(Person(id: _uuid.v4(), name: name, emoji: emoji));
    notifyListeners();
  }

  void removeMember(String id) {
    _members.removeWhere((m) => m.id == id);
    for (var item in _items) {
      item.participantIds.remove(id);
    }
    notifyListeners();
  }

  void setTitle(String v) { _title = v; notifyListeners(); }
  void setTaxPercent(double v) { _taxPercent = v; notifyListeners(); }
  void setServicePercent(double v) { _servicePercent = v; notifyListeners(); }
  void setOtherFees(double v) { _otherFees = v; notifyListeners(); }
  void setDiscount(double v) { _discountAmount = v; notifyListeners(); }
  void setPaidBy(String id) { _paidBy = id; notifyListeners(); }

  void addItem(String name, String category, double price, int qty) {
    _items.add(BillItem(id: _uuid.v4(), name: name, category: category, price: price, qty: qty));
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void toggleParticipant(String itemId, String userId) {
    final item = _items.firstWhere((i) => i.id == itemId);
    if (item.participantIds.contains(userId)) {
      item.participantIds.remove(userId);
    } else {
      item.participantIds.add(userId);
    }
    notifyListeners();
  }

  bool get canCalculate {
    if (_title.trim().isEmpty || _items.isEmpty || _paidBy == null) return false;
    return _items.every((i) => i.participantIds.isNotEmpty);
  }

  Map<String, Map<String, double>> calculateSplit() {
    Map<String, double> userSubtotals = {};

    for (var item in _items) {
      if (item.participantIds.isEmpty) continue;
      double share = item.subtotal / item.participantIds.length;
      for (var uid in item.participantIds) {
        userSubtotals[uid] = (userSubtotals[uid] ?? 0) + share;
      }
    }

    Map<String, Map<String, double>> results = {};
    double totalSub = subtotal;
    int totalMembers = _members.length;

    for (var member in _members) {
      double uSubtotal = userSubtotals[member.id] ?? 0;
      double ratio = totalSub > 0 ? (uSubtotal / totalSub) : 0;
      
      double uDiscount = _discountAmount * ratio;
      double uTax = taxAmount * ratio;
      double uService = serviceAmount * ratio;
      double uOther = totalMembers > 0 ? (_otherFees / totalMembers) : 0;
      
      double uTotal = (uSubtotal - uDiscount) + uTax + uService + uOther;

      if (uSubtotal > 0 || _otherFees > 0 || _discountAmount > 0) {
        results[member.id] = {
          'subtotal': uSubtotal,
          'discount': uDiscount,
          'tax': uTax,
          'service': uService,
          'other': uOther,
          'total': uTotal,
        };
      }
    }
    return results;
  }

  String formatRp(num value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
  
  void resetAll() {
    _members.clear();
    _title = '';
    _items.clear();
    _taxPercent = 0;
    _servicePercent = 0;
    _otherFees = 0;
    _discountAmount = 0;
    _paidBy = null;
    notifyListeners();
  }
}
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/app_data.dart';

class BillProvider extends ChangeNotifier {
  final Uuid _uuid = const Uuid();

  // Data teman-teman (bisa diubah nanti)
  final List<Person> members = [
    Person(id: 'u1', name: 'Andi', emoji: '👨'),
    Person(id: 'u2', name: 'Budi', emoji: '🧑'),
    Person(id: 'u3', name: 'Citra', emoji: '👩'),
    Person(id: 'u4', name: 'Dewi', emoji: '👱‍♀️'),
  ];

  String _title = '';
  List<BillItem> _items = [];
  double _taxPercent = 0;
  double _servicePercent = 0;
  double _tipAmount = 0;
  String? _paidBy;

  String get title => _title;
  List<BillItem> get items => _items;
  double get taxPercent => _taxPercent;
  double get servicePercent => _servicePercent;
  double get tipAmount => _tipAmount;
  String? get paidBy => _paidBy;

  // Kalkulasi Total
  double get subtotal => _items.fold(0, (s, i) => s + i.subtotal);
  double get taxAmount => subtotal * _taxPercent / 100;
  double get serviceAmount => subtotal * _servicePercent / 100;
  double get grandTotal => subtotal + taxAmount + serviceAmount + _tipAmount;

  bool get canSave => _title.trim().isNotEmpty && _items.isNotEmpty && _paidBy != null && _items.every((i) => i.participantIds.isNotEmpty);

  void setTitle(String v) { _title = v; notifyListeners(); }
  void setTaxPercent(double v) { _taxPercent = v; notifyListeners(); }
  void setServicePercent(double v) { _servicePercent = v; notifyListeners(); }
  void setTipAmount(double v) { _tipAmount = v; notifyListeners(); }
  void setPaidBy(String id) { _paidBy = id; notifyListeners(); }

  void addItem(String name, double price) {
    _items.add(BillItem(id: _uuid.v4(), name: name, price: price));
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
  
  void selectAllForItem(String itemId) {
    final item = _items.firstWhere((i) => i.id == itemId);
    if (item.participantIds.length == members.length) {
      item.participantIds.clear();
    } else {
      item.participantIds = members.map((m) => m.id).toSet();
    }
    notifyListeners();
  }

  // Fungsi pembantu format uang
  String formatRp(num value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
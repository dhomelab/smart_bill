import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class Person {
  final String id;
  final String name;
  final String emoji;

  Person({required this.id, required this.name, required this.emoji});
}

class BillItem {
  final String id;
  String name;
  double price;
  int qty;
  Set<String> participantIds;

  BillItem({
    required this.id,
    required this.name,
    required this.price,
    this.qty = 1,
    Set<String>? participantIds,
  }) : participantIds = participantIds ?? {};

  double get subtotal => price * qty;
}
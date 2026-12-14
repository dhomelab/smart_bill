import 'package:uuid/uuid.dart';

class Person {
  final String id;
  String name;
  String emoji;

  Person({required this.id, required this.name, required this.emoji});
}

class BillItem {
  final String id;
  String name;
  String category;
  double price;
  int qty;
  Set<String> participantIds;

  BillItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.qty = 1,
    Set<String>? participantIds,
  }) : participantIds = participantIds ?? {};

  double get subtotal => price * qty;
}
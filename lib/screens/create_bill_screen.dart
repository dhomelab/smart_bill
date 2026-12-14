import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bill_provider.dart';

class CreateBillScreen extends StatelessWidget {
  const CreateBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BillProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Tagihan'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Nama Tagihan
          TextField(
            decoration: const InputDecoration(labelText: 'Nama Tagihan / Resto', border: OutlineInputBorder()),
            onChanged: p.setTitle,
          ),
          const SizedBox(height: 20),
          
          // Daftar Item
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daftar Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: () => _showAddItemDialog(context, p),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              )
            ],
          ),
          
          if (p.items.isEmpty)
            const Text('Belum ada item. Klik Tambah.', style: TextStyle(color: Colors.grey)),
            
          ...p.items.map((item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.name} (${item.qty}x)', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(p.formatRp(item.subtotal)),
                    ],
                  ),
                  const Divider(),
                  const Text('Siapa yang makan/minum ini?', style: TextStyle(fontSize: 12)),
                  Wrap(
                    spacing: 8,
                    children: p.members.map((m) {
                      final selected = item.participantIds.contains(m.id);
                      return FilterChip(
                        label: Text('${m.emoji} ${m.name}'),
                        selected: selected,
                        onSelected: (_) => p.toggleParticipant(item.id, m.id),
                      );
                    }).toList(),
                  )
                ],
              ),
            ),
          )),

          const SizedBox(height: 20),

          // Pajak & Service
          const Text('Pajak & Servis', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              const Text('Pajak (%)'),
              Expanded(child: Slider(value: p.taxPercent, max: 20, divisions: 20, label: '${p.taxPercent.toInt()}%', onChanged: p.setTaxPercent)),
            ],
          ),
          Row(
            children: [
              const Text('Servis (%)'),
              Expanded(child: Slider(value: p.servicePercent, max: 20, divisions: 20, label: '${p.servicePercent.toInt()}%', onChanged: p.setServicePercent)),
            ],
          ),

          const SizedBox(height: 20),

          // Siapa yang bayar
          const Text('Siapa yang bayar dulu?', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: p.members.map((m) {
              return ChoiceChip(
                label: Text(m.name),
                selected: p.paidBy == m.id,
                onSelected: (_) => p.setPaidBy(m.id),
              );
            }).toList(),
          ),

          const SizedBox(height: 40),

          // Total
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(p.formatRp(p.grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue)),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, BillProvider p) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Item')),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Harga (Angka saja)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text) ?? 0;
              if (name.isNotEmpty && price > 0) {
                p.addItem(name, price);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          )
        ],
      )
    );
  }
}
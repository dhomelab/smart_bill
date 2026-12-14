import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/bill_provider.dart';
import 'summary_screen.dart';

class InputBillScreen extends StatelessWidget {
  const InputBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BillProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Isi Tagihan'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(labelText: 'Nama Resto / Acara', border: OutlineInputBorder()),
            onChanged: p.setTitle,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daftar Pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              TextButton.icon(
                onPressed: () => _showAddItemDialog(context, p),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              )
            ],
          ),
          if (p.items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Belum ada pesanan.', style: TextStyle(color: Colors.grey))),
            ),
          ...p.items.map((item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.name} (${item.qty}x)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Row(
                        children: [
                          Text(p.formatRp(item.subtotal), style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            onPressed: () => p.removeItem(item.id),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          )
                        ],
                      ),
                    ],
                  ),
                  Text('Kategori: ${item.category}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Divider(),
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
                  ),
                  if (item.participantIds.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('⚠️ Pilih minimal 1 orang', style: TextStyle(color: Colors.red, fontSize: 12)),
                    )
                ],
              ),
            ),
          )),
          
          const SizedBox(height: 20),
          const Text('Pajak & Servis (Persen)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Row(
            children: [
              const Text('Pajak (%)'),
              Expanded(child: Slider(value: p.taxPercent, max: 20, divisions: 20, label: '${p.taxPercent.toInt()}%', onChanged: p.setTaxPercent)),
              Text('${p.taxPercent.toInt()}%'),
            ],
          ),
          Row(
            children: [
              const Text('Servis (%)'),
              Expanded(child: Slider(value: p.servicePercent, max: 20, divisions: 20, label: '${p.servicePercent.toInt()}%', onChanged: p.setServicePercent)),
              Text('${p.servicePercent.toInt()}%'),
            ],
          ),

          const SizedBox(height: 20),
          const Text('Diskon & Biaya Tambahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Diskon / Voucher (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, NumberFormatting()],
            onChanged: (v) => p.setDiscount(double.tryParse(v.replaceAll('.', '')) ?? 0),
          ),
          const SizedBox(height: 10),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Parkir / Ongkir / Tip (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, NumberFormatting()],
            onChanged: (v) => p.setOtherFees(double.tryParse(v.replaceAll('.', '')) ?? 0),
          ),
          
          const SizedBox(height: 20),
          const Text('Siapa yang bayar dulu di kasir?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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

          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text(p.formatRp(p.subtotal))]),
                if (p.discountAmount > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Diskon', style: TextStyle(color: Colors.red)), Text('- ${p.formatRp(p.discountAmount)}', style: const TextStyle(color: Colors.red))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Pajak & Servis'), Text(p.formatRp(p.taxAmount + p.serviceAmount))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Biaya Tambahan'), Text(p.formatRp(p.otherFees))]),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL KASIR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(p.formatRp(p.grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.canCalculate ? Colors.green : Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: p.canCalculate ? () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SummaryScreen()));
            } : null,
            child: const Text('Hitung Pembagian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, BillProvider p) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    String selectedCategory = 'Makanan';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Item'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Barang/Makanan')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: ['Makanan', 'Minuman', 'Barang'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => selectedCategory = v!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: priceCtrl, 
                          decoration: const InputDecoration(labelText: 'Harga Satuan', prefixText: 'Rp '), 
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly, NumberFormatting()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number),
                      ),
                    ],
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final price = double.tryParse(priceCtrl.text.replaceAll('.', '')) ?? 0;
                  final qty = int.tryParse(qtyCtrl.text) ?? 1;
                  if (name.isNotEmpty && price > 0 && qty > 0) {
                    p.addItem(name, selectedCategory, price, qty);
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Tambah'),
              )
            ],
          );
        }
      )
    );
  }
}

// Helper untuk format titik otomatis (20.000)
class NumberFormatting extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    String formatted = '';
    int count = 0;
    for (int i = newText.length - 1; i >= 0; i--) {
      formatted = newText[i] + formatted;
      count++;
      if (count % 3 == 0 && i != 0) formatted = '.' + formatted;
    }
    return newValue.copyWith(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }
}
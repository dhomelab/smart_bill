import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/bill_provider.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BillProvider>();
    final splitData = p.calculateSplit();
    final payer = p.members.firstWhere((m) => m.id == p.paidBy);

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Pembagian'), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 60),
                const SizedBox(height: 10),
                Text(p.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text('Total Kasir: ${p.formatRp(p.grandTotal)}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
          ),
          const Divider(height: 40),
          const Text('Rincian Per Orang:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          
          ...p.members.map((m) {
            if (!splitData.containsKey(m.id)) return const SizedBox.shrink();
            final data = splitData[m.id]!;
            
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${m.emoji} ${m.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(p.formatRp(data['total']!), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: [
                        Text('Makanan: ${p.formatRp(data['subtotal']!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        if (data['discount']! > 0) Text('Diskon: -${p.formatRp(data['discount']!)}', style: const TextStyle(fontSize: 12, color: Colors.red)),
                        Text('Pajak+Servis: ${p.formatRp(data['tax']! + data['service']!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        if (data['other']! > 0) Text('Tambahan: ${p.formatRp(data['other']!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    )
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange)),
            child: Column(
              children: [
                Text('${payer.emoji} ${payer.name} telah menalangi pembayaran.', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Silakan teman-teman mentransfer uangnya ke:', textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(payer.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.orange)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
            icon: const Icon(Icons.share),
            label: const Text('Bagikan ke WhatsApp (Copy)'),
            onPressed: () {
              String shareText = '🧾 *${p.title}*\n';
              shareText += 'Total Kasir: ${p.formatRp(p.grandTotal)}\n\n';
              shareText += 'Rincian Pembagian:\n';
              
              for (var m in p.members) {
                if (splitData.containsKey(m.id)) {
                  shareText += '${m.emoji} ${m.name}: *${p.formatRp(splitData[m.id]!['total']!)}*\n';
                }
              }
              
              shareText += '\n💸 *${payer.name}* telah bayar dulu.\n';
              shareText += 'Silakan transfer ke:\n*${payer.name}*\n\nTerima kasih! 🙏';

              Clipboard.setData(ClipboardData(text: shareText)).then((_) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Teks berhasil di-copy! Silakan paste di WhatsApp.')));
              });
            },
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Selesai & Kembali ke Home'),
          )
        ],
      ),
    );
  }
}
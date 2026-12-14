import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bill_provider.dart';
import 'input_bill_screen.dart';

class SetupMembersScreen extends StatefulWidget {
  const SetupMembersScreen({super.key});

  @override
  State<SetupMembersScreen> createState() => _SetupMembersScreenState();
}

class _SetupMembersScreenState extends State<SetupMembersScreen> {
  final nameCtrl = TextEditingController();
  String selectedEmoji = '👨';

  final List<String> emojis = ['👨', '👩', '🧑', '👱‍♀️', '👴', '👵', '👦', '👧'];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BillProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Siapa yang Patungan?'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Teman', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: selectedEmoji,
                  items: emojis.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 24)))).toList(),
                  onChanged: (v) => setState(() => selectedEmoji = v!),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isNotEmpty) {
                      p.addMember(nameCtrl.text.trim(), selectedEmoji);
                      nameCtrl.clear();
                    }
                  },
                  child: const Text('Tambah'),
                )
              ],
            ),
          ),
          Expanded(
            child: p.members.isEmpty
                ? const Center(child: Text('Belum ada anggota. Tambahkan minimal 2 orang.'))
                : ListView.builder(
                    itemCount: p.members.length,
                    itemBuilder: (ctx, i) {
                      final m = p.members[i];
                      return ListTile(
                        leading: Text(m.emoji, style: const TextStyle(fontSize: 24)),
                        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => p.removeMember(m.id),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.members.length >= 2 ? Colors.blue : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: p.members.length >= 2 ? () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const InputBillScreen()));
                  } : null,
                  child: const Text('Lanjut Isi Tagihan', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bill_provider.dart';
import 'setup_members_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // LOGO APLIKASI
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.receipt_long_rounded, 
                  size: 100, 
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 30),
              
              // TEKS BRANDING
              const Text(
                'Smart Bill', 
                style: TextStyle(
                  fontSize: 36, 
                  fontWeight: FontWeight.w900, 
                  color: Colors.blue,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pembagian Tagihan Cerdas', 
                style: TextStyle(
                  fontSize: 16, 
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const Spacer(),
              
              // FITUR UNGGULAN
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildFeature(Icons.people, 'Patungan'),
                  _buildFeature(Icons.pie_chart, 'Split Adil'),
                  _buildFeature(Icons.offline_bolt, 'Offline'),
                ],
              ),
              const SizedBox(height: 40),

              // TOMBOL MULAI
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    context.read<BillProvider>().resetAll();
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const SetupMembersScreen())
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_circle_outline),
                      SizedBox(width: 8),
                      Text(
                        'Mulai Patungan Baru', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue.shade300, size: 30),
        const SizedBox(height: 8),
        Text(
          label, 
          style: TextStyle(
            color: Colors.grey.shade600, 
            fontSize: 12,
            fontWeight: FontWeight.bold
          )
        ),
      ],
    );
  }
}
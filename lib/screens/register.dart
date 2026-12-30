import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _phone = TextEditingController();
  bool _agree = false;

  @override
  void dispose() {
    _name.dispose();
    _surname.dispose();
    _phone.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textDim),
        prefixIcon: Icon(icon, color: AppColors.purpleLight),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.purple, width: 1.5)),
      );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Davom etish uchun namuna shartiga rozilik bering')),
      );
      return;
    }
    Store.I.register(_name.text, _surname.text, _phone.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: appBackground(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Align(alignment: Alignment.centerRight, child: DemoBadge()),
                  const SizedBox(height: 20),
                  Center(child: Image.asset('assets/eth_logo.png', width: 120, height: 120)),
                  const SizedBox(height: 16),
                  const Text('ETH Wallet',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(height: 6),
                  const Text('Namuna hamyon ilovasi · o‘quv maqsadida',
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.textDim)),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _name,
                    style: const TextStyle(color: AppColors.text),
                    decoration: _dec('Ism', Icons.person_outline),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Ismni kiriting' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _surname,
                    style: const TextStyle(color: AppColors.text),
                    decoration: _dec('Familiya', Icons.badge_outlined),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Familiyani kiriting' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: AppColors.text),
                    decoration: _dec('Telefon raqami', Icons.phone_outlined),
                    validator: (v) => (v == null || v.trim().length < 7) ? 'To‘g‘ri raqam kiriting' : null,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: glass(radius: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.purpleLight, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Bu o‘quv maqsadidagi namuna ilova. Haqiqiy pul, haqiqiy karta yoki hujjat ma‘lumotlari so‘ralmaydi va saqlanmaydi.',
                            style: TextStyle(color: AppColors.textDim, fontSize: 12.5, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: _agree,
                    onChanged: (v) => setState(() => _agree = v ?? false),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.purple,
                    title: const Text('Bu namuna ilova ekanini tushundim',
                        style: TextStyle(color: AppColors.text, fontSize: 14)),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Kirish',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

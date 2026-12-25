// lib/screens/edit_career_screen.dart
import 'package:flutter/material.dart';

class EditCareerScreen extends StatefulWidget {
  final Map<String, dynamic> career;
  final Function(Map<String, dynamic>) onSave;
  const EditCareerScreen({super.key, required this.career, required this.onSave});

  @override
  State<EditCareerScreen> createState() => _EditCareerScreenState();
}

class _EditCareerScreenState extends State<EditCareerScreen> {
  final _primary = TextEditingController();
  final _roles = TextEditingController();
  final _companies = TextEditingController();

  @override
  void initState() {
    super.initState();
    final c = widget.career;
    _primary.text = c['primary'] ?? '';
    _roles.text = (c['roles'] as List?)?.join(', ') ?? '';
    _companies.text = (c['companies'] as List?)?.join(', ') ?? '';
  }

  @override
  void dispose() {
    _primary.dispose(); _roles.dispose(); _companies.dispose();
    super.dispose();
  }

  void _save() {
    widget.onSave({
      'primary': _primary.text.trim(),
      'roles': _roles.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'companies': _companies.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
        title: const Text('Career Interests'), elevation: 0,
        actions: [
          TextButton(onPressed: _save,
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _field('Primary Interest', _primary, 'e.g. Software Engineering'),
            _field('Preferred Roles (comma separated)', _roles, 'e.g. Full Stack Developer, Backend Engineer'),
            _field('Target Companies (comma separated)', _companies, 'e.g. Google, Microsoft, Amazon'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity, height: 44,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                child: const Text('Save Career Interests', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
        const SizedBox(height: 5),
        TextField(controller: ctrl, style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint, hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
          )),
      ]),
    );
  }
}

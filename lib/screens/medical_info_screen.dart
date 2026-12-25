// lib/screens/medical_info_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MedicalInfoScreen extends StatefulWidget {
  final Map<String, dynamic> medical;
  final Function(Map<String, dynamic>) onSave;

  const MedicalInfoScreen({super.key, required this.medical, required this.onSave});

  @override
  State<MedicalInfoScreen> createState() => _MedicalInfoScreenState();
}

class _MedicalInfoScreenState extends State<MedicalInfoScreen> {
  String _bloodType = '';
  String _allergies = '';
  String _conditions = '';
  String _medications = '';
  String _emergencyName = '';
  String _emergencyRelation = '';
  String _emergencyPhone = '';
  String _notes = '';
  bool _saving = false;

  final _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _relations = ['Father', 'Mother', 'Sibling', 'Spouse', 'Guardian', 'Other'];

  @override
  void initState() {
    super.initState();
    final m = widget.medical;
    _bloodType = m['bloodType'] ?? '';
    _allergies = (m['allergies'] as List?)?.join(', ') ?? '';
    _conditions = (m['conditions'] as List?)?.join(', ') ?? '';
    _medications = (m['medications'] as List?)?.join(', ') ?? '';
    _emergencyName = m['emergencyName'] ?? '';
    _emergencyRelation = m['emergencyRelation'] ?? '';
    _emergencyPhone = m['emergencyPhone'] ?? '';
    _notes = m['notes'] ?? '';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final data = {
      'bloodType': _bloodType,
      'allergies': _allergies.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'conditions': _conditions.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'medications': _medications.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      'emergencyName': _emergencyName,
      'emergencyRelation': _emergencyRelation,
      'emergencyPhone': _emergencyPhone,
      'notes': _notes,
    };
    widget.onSave(data);
    setState(() => _saving = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        title: const Text('Medical Information'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _section('🩸 Basic Medical Info', [
              _dropdownField('Blood Type', _bloodType, _bloodTypes, (v) => setState(() => _bloodType = v ?? '')),
              _textField('Allergies (comma separated)', _allergies, 'e.g. Penicillin, Peanuts', (v) => _allergies = v),
              _textField('Medical Conditions (comma separated)', _conditions, 'e.g. Asthma, Diabetes, High Blood Pressure', (v) => _conditions = v),
              _textField('Current Medications (comma separated)', _medications, 'e.g. Metformin, Inhaler', (v) => _medications = v),
            ]),
            const SizedBox(height: 12),
            _section('🚨 Emergency Contact', [
              _textField('Contact Name', _emergencyName, 'e.g. Rajesh Gajbhiye', (v) => _emergencyName = v),
              _dropdownField('Relation', _emergencyRelation, _relations, (v) => setState(() => _emergencyRelation = v ?? '')),
              _textField('Phone Number', _emergencyPhone, '10-digit number', (v) => _emergencyPhone = v,
                  inputType: TextInputType.phone,
                  formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)]),
            ]),
            const SizedBox(height: 12),
            _section('📝 Additional Notes', [
              _textField('Notes', _notes, 'Any other medical info the college should know...', (v) => _notes = v, maxLines: 3),
            ]),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : const Text('Save Medical Info', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _textField(String label, String value, String hint, Function(String) onChanged,
      {int maxLines = 1, TextInputType inputType = TextInputType.text, List<TextInputFormatter>? formatters}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
          const SizedBox(height: 5),
          TextFormField(
            initialValue: value,
            maxLines: maxLines,
            keyboardType: inputType,
            inputFormatters: formatters,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
              filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownField(String label, String value, List<String> items, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            value: value.isEmpty ? null : value,
            hint: Text('Select $label', style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
            style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
            decoration: InputDecoration(
              filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
            ),
            items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

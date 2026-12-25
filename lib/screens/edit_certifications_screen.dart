// lib/screens/edit_certifications_screen.dart

import 'package:flutter/material.dart';

class EditCertificationsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> certifications;
  final Function(List<Map<String, dynamic>>) onSave;

  const EditCertificationsScreen({super.key, required this.certifications, required this.onSave});

  @override
  State<EditCertificationsScreen> createState() => _EditCertificationsScreenState();
}

class _EditCertificationsScreenState extends State<EditCertificationsScreen> {
  late List<Map<String, dynamic>> _certs;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _certs = List<Map<String, dynamic>>.from(widget.certifications.map((c) => Map<String, dynamic>.from(c)));
  }

  void _addCert() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddCertSheet(onAdd: (cert) {
        setState(() => _certs.add(cert));
      }),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    widget.onSave(_certs);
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
        title: const Text('Certifications'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCert,
        backgroundColor: const Color(0xFF2563EB),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Certification', style: TextStyle(color: Colors.white)),
      ),
      body: _certs.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🏅', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 12),
                  Text('No certifications yet', style: TextStyle(color: Color(0xFF94A3B8))),
                  SizedBox(height: 4),
                  Text('Tap + to add one', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: _certs.length,
              itemBuilder: (_, i) {
                final c = _certs[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    title: Text(c['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text('${c['issuer'] ?? ''}${c['date'] != null && c['date'] != '' ? ' • ${c['date']}' : ''}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(99)),
                          child: const Text('✓', style: TextStyle(color: Color(0xFF065F46), fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFCBD5E1), size: 20),
                          onPressed: () => setState(() => _certs.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _AddCertSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddCertSheet({required this.onAdd});

  @override
  State<_AddCertSheet> createState() => _AddCertSheetState();
}

class _AddCertSheetState extends State<_AddCertSheet> {
  final _name = TextEditingController();
  final _issuer = TextEditingController();
  final _date = TextEditingController();
  final _url = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add Certification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _field('Certificate Name *', _name, 'e.g. AWS Certified Developer'),
          _field('Issuing Organization *', _issuer, 'e.g. Amazon Web Services'),
          _field('Date (optional)', _date, 'e.g. 2025-01', inputType: TextInputType.datetime),
          _field('Certificate URL (optional)', _url, 'https://...', inputType: TextInputType.url),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity, height: 44,
            child: ElevatedButton(
              onPressed: () {
                if (_name.text.isEmpty || _issuer.text.isEmpty) return;
                widget.onAdd({'name': _name.text, 'issuer': _issuer.text, 'date': _date.text, 'url': _url.text});
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0,
              ),
              child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
          const SizedBox(height: 4),
          TextField(
            controller: ctrl, keyboardType: inputType,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint, hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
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
}

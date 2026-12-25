// lib/screens/edit_sports_screen.dart
import 'package:flutter/material.dart';

class EditSportsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> sports;
  final Function(List<Map<String, dynamic>>) onSave;
  const EditSportsScreen({super.key, required this.sports, required this.onSave});

  @override
  State<EditSportsScreen> createState() => _EditSportsScreenState();
}

class _EditSportsScreenState extends State<EditSportsScreen> {
  late List<Map<String, dynamic>> _sports;

  @override
  void initState() {
    super.initState();
    _sports = List<Map<String, dynamic>>.from(widget.sports.map((s) => Map<String, dynamic>.from(s)));
  }

  void _add() {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddSportSheet(onAdd: (s) => setState(() => _sports.add(s))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
        title: const Text('Sports & Activities'), elevation: 0,
        actions: [
          TextButton(
            onPressed: () { widget.onSave(_sports); Navigator.pop(context); },
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add, backgroundColor: const Color(0xFF2563EB),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Sport', style: TextStyle(color: Colors.white)),
      ),
      body: _sports.isEmpty
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('⚽', style: TextStyle(fontSize: 48)), SizedBox(height: 12),
              Text('No sports added yet', style: TextStyle(color: Color(0xFF94A3B8))),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: _sports.length,
              itemBuilder: (_, i) {
                final s = _sports[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text('${s['level'] ?? ''}${s['achievement'] != null && s['achievement'] != '' ? ' • ${s['achievement']}' : ''}',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                    ])),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFCBD5E1), size: 20),
                      onPressed: () => setState(() => _sports.removeAt(i)),
                    ),
                  ]),
                );
              },
            ),
    );
  }
}

class _AddSportSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddSportSheet({required this.onAdd});

  @override
  State<_AddSportSheet> createState() => _AddSportSheetState();
}

class _AddSportSheetState extends State<_AddSportSheet> {
  final _name = TextEditingController();
  final _achievement = TextEditingController();
  String _level = 'College Level';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Add Sport / Activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        const Text('Sport / Activity *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
        const SizedBox(height: 4),
        TextField(controller: _name, style: const TextStyle(fontSize: 13),
          decoration: _deco('e.g. Cricket, Chess, Dance')),
        const SizedBox(height: 10),
        const Text('Level', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: _level,
          decoration: _deco(''),
          items: ['College Level', 'District Level', 'State Level', 'National Level', 'International Level']
              .map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: (v) => setState(() => _level = v ?? 'College Level'),
        ),
        const SizedBox(height: 10),
        const Text('Achievement', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
        const SizedBox(height: 4),
        TextField(controller: _achievement, style: const TextStyle(fontSize: 13),
          decoration: _deco('e.g. College Team Captain')),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity, height: 44,
          child: ElevatedButton(
            onPressed: () {
              if (_name.text.isEmpty) return;
              widget.onAdd({'name': _name.text, 'level': _level, 'achievement': _achievement.text});
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    );
  }

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
    filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
  );
}

// lib/screens/edit_skills_screen.dart
import 'package:flutter/material.dart';

class EditSkillsScreen extends StatefulWidget {
  final List<String> skills;
  final Function(List<String>) onSave;
  const EditSkillsScreen({super.key, required this.skills, required this.onSave});

  @override
  State<EditSkillsScreen> createState() => _EditSkillsScreenState();
}

class _EditSkillsScreenState extends State<EditSkillsScreen> {
  late List<String> _skills;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _skills = List<String>.from(widget.skills);
  }

  void _add() {
    final s = _ctrl.text.trim();
    if (s.isEmpty || _skills.contains(s)) return;
    setState(() { _skills.add(s); _ctrl.clear(); });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
        title: const Text('Technical Skills'), elevation: 0,
        actions: [
          TextButton(
            onPressed: () { widget.onSave(_skills); Navigator.pop(context); },
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: const TextStyle(fontSize: 13),
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(
                      hintText: 'e.g. React, Python, AWS...',
                      hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                      filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _add,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                  child: const Text('Add', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            if (_skills.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.only(top: 32),
                child: Column(children: [
                  Text('💡', style: TextStyle(fontSize: 40)),
                  SizedBox(height: 8),
                  Text('Add your technical skills above', style: TextStyle(color: Color(0xFF94A3B8))),
                ]),
              ))
            else ...[
              Text('${_skills.length} skill${_skills.length != 1 ? 's' : ''} added',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _skills.map((s) => Chip(
                  label: Text(s, style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12, fontWeight: FontWeight.w600)),
                  backgroundColor: const Color(0xFFEFF6FF),
                  deleteIconColor: const Color(0xFF93C5FD),
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  onDeleted: () => setState(() => _skills.remove(s)),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

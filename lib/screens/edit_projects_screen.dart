// lib/screens/edit_projects_screen.dart

// import 'package:flutter/material.dart';

// class EditProjectsScreen extends StatefulWidget {
//   final List<Map<String, dynamic>> projects;
//   final Function(List<Map<String, dynamic>>) onSave;

//   const EditProjectsScreen({super.key, required this.projects, required this.onSave});

//   @override
//   State<EditProjectsScreen> createState() => _EditProjectsScreenState();
// }

// class _EditProjectsScreenState extends State<EditProjectsScreen> {
//   late List<Map<String, dynamic>> _projects;

//   @override
//   void initState() {
//     super.initState();
//     _projects = List<Map<String, dynamic>>.from(widget.projects.map((p) => Map<String, dynamic>.from(p)));
//   }

//   void _addProject() {
//     setState(() => _projects.add({'title': '', 'description': '', 'techStack': [], 'link': ''}));
//   }

//   void _removeProject(int index) {
//     setState(() => _projects.removeAt(index));
//   }

//   Future<void> _save() async {
//     final valid = _projects.where((p) => (p['title'] as String?)?.trim().isNotEmpty == true).toList();
//     await widget.onSave(valid);
//     if (mounted) Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF1F5F9),
//       appBar: AppBar(
//         title: const Text('Edit Projects', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
//         backgroundColor: Colors.white,
//         foregroundColor: const Color(0xFF1E293B),
//         elevation: 0,
//         actions: [
//           TextButton(
//             onPressed: _save,
//             child: const Text('Save', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700)),
//           ),
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           ..._projects.asMap().entries.map((entry) {
//             final i = entry.key;
//             final p = entry.value;
//             final techController = TextEditingController(
//                 text: (p['techStack'] as List?)?.join(', ') ?? '');
//             return Container(
//               margin: const EdgeInsets.only(bottom: 12),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(14),
//                 boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text('Project ${i + 1}',
//                           style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E293B))),
//                       GestureDetector(
//                         onTap: () => _removeProject(i),
//                         child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   _field('Project Title *', p['title'] ?? '', (v) => _projects[i]['title'] = v),
//                   const SizedBox(height: 10),
//                   _field('Description', p['description'] ?? '', (v) => _projects[i]['description'] = v, maxLines: 3),
//                   const SizedBox(height: 10),
//                   _field('Tech Stack (comma separated)', techController.text, (v) {
//                     _projects[i]['techStack'] = v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
//                   }),
//                   const SizedBox(height: 10),
//                   _field('Project Link (optional)', p['link'] ?? '', (v) => _projects[i]['link'] = v),
//                 ],
//               ),
//             );
//           }),
//           OutlinedButton.icon(
//             onPressed: _addProject,
//             icon: const Icon(Icons.add_rounded, size: 18),
//             label: const Text('Add Project', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//             style: OutlinedButton.styleFrom(
//               foregroundColor: const Color(0xFF2563EB),
//               side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               padding: const EdgeInsets.symmetric(vertical: 12),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _field(String label, String initial, Function(String) onChanged, {int maxLines = 1}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
//         const SizedBox(height: 4),
//         TextFormField(
//           initialValue: initial,
//           maxLines: maxLines,
//           style: const TextStyle(fontSize: 13),
//           onChanged: onChanged,
//           decoration: InputDecoration(
//             isDense: true,
//             filled: true, fillColor: const Color(0xFFF8FAFC),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
//             enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
//             focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
//           ),
//         ),
//       ],
//     );
//   }
// }


// lib/screens/edit_projects_screen.dart

import 'package:flutter/material.dart';

class EditProjectsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> projects;
  final Future<void> Function(List<Map<String, dynamic>>) onSave;

  const EditProjectsScreen({super.key, required this.projects, required this.onSave});

  @override
  State<EditProjectsScreen> createState() => _EditProjectsScreenState();
}

class _EditProjectsScreenState extends State<EditProjectsScreen> {
  late List<Map<String, dynamic>> _projects;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _projects = List<Map<String, dynamic>>.from(
        widget.projects.map((p) => Map<String, dynamic>.from(p)));
  }

  void _addProject() {
    setState(() => _projects.add({'title': '', 'description': '', 'techStack': '', 'link': ''}));
  }

  void _remove(int i) => setState(() => _projects.removeAt(i));

  Future<void> _save() async {
    final valid = _projects.where((p) => (p['title'] as String).trim().isNotEmpty).toList();
    setState(() => _saving = true);
    await widget.onSave(valid);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('Edit Projects', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._projects.asMap().entries.map((e) => _projectForm(e.key, e.value)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addProject,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Project'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              side: const BorderSide(color: Color(0xFF2563EB)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectForm(int i, Map<String, dynamic> proj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Project ${i + 1}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E293B))),
          IconButton(
            onPressed: () => _remove(i),
            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
            padding: EdgeInsets.zero, constraints: const BoxConstraints(),
          ),
        ]),
        const SizedBox(height: 10),
        _field('Project Title *', proj['title'] ?? '', (v) => proj['title'] = v),
        const SizedBox(height: 10),
        _field('Description', proj['description'] ?? '', (v) => proj['description'] = v, maxLines: 3),
        const SizedBox(height: 10),
        _field('Tech Stack (e.g. Flutter, Firebase)', proj['techStack'] ?? '', (v) => proj['techStack'] = v),
        const SizedBox(height: 10),
        _field('Project Link / GitHub URL', proj['link'] ?? '', (v) => proj['link'] = v),
      ]),
    );
  }

  Widget _field(String hint, String initial, ValueChanged<String> onChanged, {int maxLines = 1}) {
    return TextFormField(
      initialValue: initial,
      maxLines: maxLines,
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
      onChanged: onChanged,
    );
  }
}
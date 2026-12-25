// lib/screens/edit_hackathons_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditHackathonsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> hackathons;
  final Function(List<Map<String, dynamic>>) onSave;
  const EditHackathonsScreen({super.key, required this.hackathons, required this.onSave});

  @override
  State<EditHackathonsScreen> createState() => _EditHackathonsScreenState();
}

class _EditHackathonsScreenState extends State<EditHackathonsScreen> {
  late List<Map<String, dynamic>> _hacks;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _hacks = List<Map<String, dynamic>>.from(
        widget.hackathons.map((h) => Map<String, dynamic>.from(h)));
  }

  void _add() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddHackSheet(onAdd: (h) => setState(() => _hacks.add(h))),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    widget.onSave(_hacks);
    if (mounted) Navigator.pop(context);
  }

  // Upload certificate image for a specific hackathon index
  Future<void> _uploadCertificate(int index) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 85,
  );
  if (picked == null) return;

  final file = File(picked.path);
  final uid = FirebaseAuth.instance.currentUser?.uid;

  // FIX: check auth before attempting upload
  if (uid == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('You must be logged in to upload'),
      backgroundColor: Color(0xFFE53E3E),
      behavior: SnackBarBehavior.floating,
    ));
    return;
  }

  setState(() => _hacks[index]['_uploading'] = true);

  try {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

    // FIX: print the exact path being used so you can verify it in console
    final storagePath = 'certificates/$uid/$fileName';
    debugPrint('Uploading to: $storagePath');
    debugPrint('File exists: ${await file.exists()}');
    debugPrint('File size: ${await file.length()} bytes');

    final ref = FirebaseStorage.instance.ref().child(storagePath);

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // FIX: listen to upload progress so you can see if it starts at all
    uploadTask.snapshotEvents.listen((snapshot) {
      final progress = snapshot.bytesTransferred / snapshot.totalBytes;
      debugPrint('Upload progress: ${(progress * 100).toStringAsFixed(0)}%');
    });

    final snapshot = await uploadTask;
    final downloadUrl = await snapshot.ref.getDownloadURL();
    debugPrint('Upload complete. URL: $downloadUrl');

    setState(() {
      _hacks[index]['certificateUrl'] = downloadUrl;
      _hacks[index]['_uploading'] = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Certificate uploaded successfully!'),
        backgroundColor: Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ));
    }
  } on FirebaseException catch (e) {
    // FIX: show the specific Firebase error code + message
    debugPrint('FirebaseException: code=${e.code} message=${e.message}');
    setState(() => _hacks[index]['_uploading'] = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Upload failed [${e.code}]: ${e.message}'),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
      ));
    }
  } catch (e) {
    debugPrint('Unknown upload error: $e');
    setState(() => _hacks[index]['_uploading'] = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Upload failed: $e'),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }
}

  // Remove uploaded certificate
  Future<void> _removeCertificate(int index) async {
    final url = _hacks[index]['certificateUrl'] as String?;
    if (url == null) return;

    // Confirm before deleting
    Future<void> _removeCertificate(int index) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text('Remove Certificate',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      content: const Text('Are you sure you want to remove this certificate?',
          style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Remove',
              style: TextStyle(color: Color(0xFFE53E3E))),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  final url = _hacks[index]['certificateUrl'] as String?;

  // Only attempt Storage deletion if it's actually a Firebase Storage URL
  if (url != null && url.contains('firebasestorage.googleapis.com')) {
    try {
      await FirebaseStorage.instance.refFromURL(url).delete();
    } catch (e) {
      // Silently ignore — file may already be deleted or URL is external
      debugPrint('Storage delete skipped: $e');
    }
  }

  // Always clear the URL from local data regardless
  setState(() => _hacks[index].remove('certificateUrl'));
  }
  }

  Color _badgeColor(String result) {
    switch (result) {
      case 'Winner':    return const Color(0xFFFEF3C7);
      case 'Runner Up': return const Color(0xFFE0F2FE);
      case 'Top 10':    return const Color(0xFFF3E8FF);
      default:          return const Color(0xFFF1F5F9);
    }
  }

  Color _badgeText(String result) {
    switch (result) {
      case 'Winner':    return const Color(0xFF92400E);
      case 'Runner Up': return const Color(0xFF0369A1);
      case 'Top 10':    return const Color(0xFF6B21A8);
      default:          return const Color(0xFF475569);
    }
  }

  String _resultEmoji(String result) {
    switch (result) {
      case 'Winner':    return '🥇';
      case 'Runner Up': return '🥈';
      case 'Top 10':    return '🏆';
      default:          return '⚡';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        title: const Text('Hackathons'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Save',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: const Color(0xFF2563EB),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Hackathon', style: TextStyle(color: Colors.white)),
      ),
      body: _hacks.isEmpty
          ? const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('⚡', style: TextStyle(fontSize: 48)),
                SizedBox(height: 12),
                Text('No hackathons yet',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
                SizedBox(height: 4),
                Text('Tap + to add your first hackathon',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
              ]),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: _hacks.length,
              itemBuilder: (_, i) => _buildHackCard(i),
            ),
    );
  }

  Widget _buildHackCard(int i) {
    final h = _hacks[i];
    final result = h['result'] ?? 'Participant';
    final certUrl = h['certificateUrl'] as String?;
    final uploading = h['_uploading'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Top row: info + delete ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Emoji icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _badgeColor(result),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_resultEmoji(result),
                  style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            // Name + badges
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(h['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                        color: Color(0xFF1E293B))),
                const SizedBox(height: 5),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: _badgeColor(result),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(result,
                        style: TextStyle(color: _badgeText(result),
                            fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  if ((h['date'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.calendar_today_rounded,
                        size: 11, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 3),
                    Text(h['date'],
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                  ],
                ]),
                if ((h['prize'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.emoji_events_rounded,
                        size: 13, color: Color(0xFF059669)),
                    const SizedBox(width: 4),
                    Text('Prize: ${h['prize']}',
                        style: const TextStyle(color: Color(0xFF059669),
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ],
              ]),
            ),
            // Delete button
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFCBD5E1), size: 20),
              onPressed: () => setState(() => _hacks.removeAt(i)),
            ),
          ]),
        ),

        // ── Divider ─────────────────────────────────────────────────────────
        const Divider(height: 1, color: Color(0xFFF1F5F9)),

        // ── Certificate section ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.workspace_premium_rounded,
                  size: 14, color: Color(0xFF64748B)),
              const SizedBox(width: 6),
              const Text('Certificate',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: Color(0xFF374151))),
              const Spacer(),
              if (certUrl != null && !uploading)
                GestureDetector(
                  onTap: () => _removeCertificate(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 12, color: Color(0xFFDC2626)),
                      SizedBox(width: 3),
                      Text('Remove',
                          style: TextStyle(color: Color(0xFFDC2626),
                              fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ]),
            const SizedBox(height: 10),

            // State 1: uploading
            if (uploading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Column(children: [
                  SizedBox(width: 24, height: 24,
                      child: CircularProgressIndicator(
                          color: Color(0xFF2563EB), strokeWidth: 2.5)),
                  SizedBox(height: 8),
                  Text('Uploading certificate...',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ]),
              )

            // State 2: certificate uploaded
            else if (certUrl != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF059669), size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Certificate uploaded',
                          style: TextStyle(color: Color(0xFF166534),
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      Text('Tap the image to view full size',
                          style: TextStyle(color: Color(0xFF4ADE80), fontSize: 11)),
                    ]),
                  ),
                  // Thumbnail
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GestureDetector(
                      onTap: () => _viewCertificate(context, certUrl),
                      child: Image.network(
                        certUrl,
                        width: 52, height: 52,
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : const SizedBox(width: 52, height: 52,
                                child: Center(child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Color(0xFF059669)))),
                        errorBuilder: (_, __, ___) => Container(
                          width: 52, height: 52,
                          color: const Color(0xFFE2E8F0),
                          child: const Icon(Icons.broken_image_rounded,
                              color: Color(0xFF94A3B8)),
                        ),
                      ),
                    ),
                  ),
                ]),
              )

            // State 3: no certificate yet
            else
              GestureDetector(
                onTap: () => _uploadCertificate(i),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF2563EB).withOpacity(0.3),
                        style: BorderStyle.solid),
                  ),
                  child: const Column(children: [
                    Icon(Icons.upload_file_rounded,
                        color: Color(0xFF2563EB), size: 28),
                    SizedBox(height: 6),
                    Text('Tap to upload certificate',
                        style: TextStyle(color: Color(0xFF2563EB),
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('JPG, PNG supported',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  // Full screen certificate viewer
  void _viewCertificate(BuildContext context, String url) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Certificate', style: TextStyle(fontSize: 15)),
          actions: [
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        body: Center(
          child: InteractiveViewer(
            child: Image.network(
              url,
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator(color: Colors.white)),
              errorBuilder: (_, __, ___) => const Center(
                child: Text('Failed to load image',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}

// ── Add Hackathon Bottom Sheet ────────────────────────────────────────────────

class _AddHackSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddHackSheet({required this.onAdd});

  @override
  State<_AddHackSheet> createState() => _AddHackSheetState();
}

class _AddHackSheetState extends State<_AddHackSheet> {
  final _name  = TextEditingController();
  final _date  = TextEditingController();
  final _prize = TextEditingController();
  String _result = 'Participant';

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _prize.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Handle bar
        Center(
          child: Container(width: 36, height: 4,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(99))),
        ),
        const SizedBox(height: 16),
        const Text('Add Hackathon',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('You can upload the certificate after adding',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 16),

        _field('Hackathon Name *', _name, 'e.g. Smart India Hackathon 2025'),

        const Text('Result *',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: Color(0xFF374151))),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: _result,
          decoration: InputDecoration(
            filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
          ),
          items: ['Winner', 'Runner Up', 'Top 10', 'Participant']
              .map((r) => DropdownMenuItem(value: r,
                  child: Text(r, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: (v) => setState(() => _result = v ?? 'Participant'),
        ),
        const SizedBox(height: 10),

        _field('Date (optional)', _date, 'e.g. March 2025'),
        _field('Prize (optional)', _prize, 'e.g. ₹1,00,000'),
        const SizedBox(height: 8),

        SizedBox(
          width: double.infinity, height: 46,
          child: ElevatedButton(
            onPressed: () {
              if (_name.text.trim().isEmpty) return;
              widget.onAdd({
                'name':   _name.text.trim(),
                'result': _result,
                'date':   _date.text.trim(),
                'prize':  _prize.text.trim(),
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: const Text('Add Hackathon',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ),
      ]),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: Color(0xFF374151))),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
          ),
        ),
      ]),
    );
  }
}
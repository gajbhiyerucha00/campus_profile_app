// lib/screens/teacher_dashboard.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final _profileService = ProfileService();
  final _authService    = AuthService();

  // ── FIXED: single controller shared across both tabs ──────────────────────
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _filtered = [];
  bool   _loading     = true;
  String _search      = '';
  String _branch      = 'All Departments';
  String _year        = 'All Years';
  int    _selectedNav = 0;
  Map<String, dynamic>? _selectedStudent;

  final _branches = [
    'All Departments','Computer Science','Electronics','Mechanical',
    'Civil','Chemical','Electrical','Information Technology',
  ];
  final _years = ['All Years','1st Year','2nd Year','3rd Year','4th Year'];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    final students = await _profileService.getAllStudents();
    setState(() { _students = students; _filtered = students; _loading = false; });
  }

  void _applyFilters() {
    setState(() {
      _filtered = _students.where((s) {
        final q = _search.toLowerCase();
        final matchSearch = q.isEmpty ||
            (s['name']  ?? '').toString().toLowerCase().contains(q) ||
            (s['prn']   ?? '').toString().toLowerCase().contains(q) ||
            (s['email'] ?? '').toString().toLowerCase().contains(q) ||
            (s['branch']?? '').toString().toLowerCase().contains(q) ||
            (s['medical']?['bloodType'] ?? '').toString().toLowerCase().contains(q) ||
            List<String>.from(s['skills'] ?? []).any((sk) => sk.toLowerCase().contains(q)) ||
            List<Map>.from(s['certifications'] ?? []).any((c) => (c['name'] ?? '').toString().toLowerCase().contains(q)) ||
            List<Map>.from(s['hackathons']     ?? []).any((h) => (h['name'] ?? '').toString().toLowerCase().contains(q)) ||
            List<String>.from(s['medical']?['conditions'] ?? []).any((c) => c.toLowerCase().contains(q)) ||
            List<String>.from(s['medical']?['allergies']  ?? []).any((a) => a.toLowerCase().contains(q));
        final matchBranch = _branch == 'All Departments' || s['branch'] == _branch;
        final matchYear   = _year   == 'All Years'       || s['year']   == _year;
        return matchSearch && matchBranch && matchYear;
      }).toList();
    });
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Color _pctColor(int pct) => pct >= 80
      ? const Color(0xFF059669)
      : pct >= 50 ? const Color(0xFFD97706) : const Color(0xFFEF4444);

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Color(0xFF059669))));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: SafeArea(child: Column(children: [
        // Top bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            const Icon(Icons.school_rounded, color: Color(0xFF059669), size: 22),
            const SizedBox(width: 8),
            const Text('CampusProfile',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const Spacer(),
            const Text('Faculty', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF059669), radius: 16,
              child: Text(
                (FirebaseAuth.instance.currentUser?.displayName ?? 'T')[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _signOut,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8)),
                child: const Text('Sign Out',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ),
            ),
          ]),
        ),

        Expanded(
          child: _selectedStudent != null
              ? _buildStudentProfile(_selectedStudent!)
              : _selectedNav == 0
                  ? _buildDashboard()
                  : _buildStudentsList(),
        ),
      ])),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedNav,
        onTap: (i) => setState(() { _selectedNav = i; _selectedStudent = null; }),
        selectedItemColor: const Color(0xFF059669),
        unselectedItemColor: const Color(0xFF94A3B8),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded),    label: 'Students'),
        ],
      ),
    );
  }

  // ── Dashboard tab ─────────────────────────────────────────────────────────
  Widget _buildDashboard() {
    final total = _students.length;
    final avgCompletion = total > 0
        ? (_students.map((s) => s['profileComplete'] as int? ?? 0)
                .reduce((a, b) => a + b) / total).round()
        : 0;
    final withCerts = _students.where((s) => (s['certifications'] as List?)?.isNotEmpty == true).length;
    final withHacks = _students.where((s) => (s['hackathons']     as List?)?.isNotEmpty == true).length;

    return RefreshIndicator(
      onRefresh: _loadStudents,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dashboard',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          const Text('Overview of all student profiles',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 16),

          // ── FIXED: shared controller ──────────────────────────────────────
          _searchBar(),
          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2, shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
            children: [
              _statCard('👥', '$total',           'Total Students'),
              _statCard('📊', '$avgCompletion%',  'Avg Completion'),
              _statCard('🏅', '$withCerts',       'With Certifications'),
              _statCard('⚡', '$withHacks',       'Hackathon Participants'),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Recent Students',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 10),

          // Show filtered list if search is active, otherwise show first 5
          ...(_search.isNotEmpty ? _filtered : _students.take(5).toList())
              .map((s) => _studentCard(s)),
        ]),
      ),
    );
  }

  // ── Students tab ──────────────────────────────────────────────────────────
  Widget _buildStudentsList() {
    return Column(children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          // ── FIXED: same shared controller ────────────────────────────────
          _searchBar(),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _filterDropdown(
              value: _branch, items: _branches,
              onChanged: (v) { setState(() => _branch = v ?? 'All Departments'); _applyFilters(); },
            )),
            const SizedBox(width: 8),
            Expanded(child: _filterDropdown(
              value: _year, items: _years,
              onChanged: (v) { setState(() => _year = v ?? 'All Years'); _applyFilters(); },
            )),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('${_filtered.length} students',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        ),
      ),
      Expanded(
        child: RefreshIndicator(
          onRefresh: _loadStudents,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _filtered.length,
            itemBuilder: (_, i) => _studentCard(_filtered[i]),
          ),
        ),
      ),
    ]);
  }

  // ── Shared search bar using the single controller ─────────────────────────
  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: TextField(
        controller: _searchController,           // ← shared controller
        onChanged: (v) { _search = v; _applyFilters(); },
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search by name, PRN, skill, blood type...',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF94A3B8)),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _search = '');
                    _applyFilters();
                  },
                )
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true, fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        isDense: true,
        style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B)),
        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF94A3B8)),
        items: items.map((b) => DropdownMenuItem(
          value: b,
          child: Text(b, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12)),
        )).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ── Student profile view ──────────────────────────────────────────────────
  Widget _buildStudentProfile(Map<String, dynamic> s) {
    final pct        = s['profileComplete'] as int? ?? 0;
    final certs      = List<Map<String, dynamic>>.from(s['certifications'] ?? []);
    final hackathons = List<Map<String, dynamic>>.from(s['hackathons']     ?? []);
    final sports     = List<Map<String, dynamic>>.from(s['sports']         ?? []);
    final skills     = List<String>.from(s['skills']                       ?? []);
    final career     = Map<String, dynamic>.from(s['careerInterests']      ?? {});
    final medical    = Map<String, dynamic>.from(s['medical']              ?? {});
    final projects   = List<Map<String, dynamic>>.from(s['projects']       ?? []);

    return Column(children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(children: [
          TextButton.icon(
            onPressed: () => setState(() => _selectedStudent = null),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Back to Students'),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF059669)),
          ),
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [

            // Header card
            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text((s['name'] ?? 'S')[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 22,
                          fontWeight: FontWeight.bold))),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s['name'] ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  Text('${s['prn'] ?? ''} • ${s['branch'] ?? ''}',
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(children: [
                    _chipWhite(s['year'] ?? ''),
                    const SizedBox(width: 6),
                    _chipWhite('$pct% Complete',
                        textColor: _pctColor(pct), bg: Colors.white),
                  ]),
                ])),
              ]),
            ),
            const SizedBox(height: 14),

            // Contact
            _viewCard('📋 Contact Information', [
              _viewRow('Email',  s['email']  ?? ''),
              _viewRow('Mobile', s['mobile'] ?? ''),
              _viewRow('PRN',    s['prn']    ?? ''),
            ]),

            // Medical
            _viewCard('🏥 Medical Information', [
              // Blood type
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(children: [
                  const Text('🩸', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Blood Type',
                        style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500)),
                    Text(
                      (medical['bloodType'] ?? '').toString().isNotEmpty
                          ? medical['bloodType'] : 'Not provided',
                      style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold,
                        color: (medical['bloodType'] ?? '').toString().isNotEmpty
                            ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
                      ),
                    ),
                  ]),
                ]),
              ),
              _medicalViewBlock('⚠️  Allergies',
                  List<String>.from(medical['allergies'] ?? []),
                  'No allergies recorded',
                  const Color(0xFFFEF9C3), const Color(0xFF854D0E)),
              _medicalViewBlock('🫀  Medical Conditions',
                  List<String>.from(medical['conditions'] ?? []),
                  'No conditions recorded',
                  const Color(0xFFFFF7ED), const Color(0xFFC2410C)),
              if ((medical['medications'] as List?)?.isNotEmpty == true)
                _medicalViewBlock('💊  Medications',
                    List<String>.from(medical['medications'] ?? []),
                    '',
                    const Color(0xFFEFF6FF), const Color(0xFF1D4ED8)),
              if ((medical['emergencyName'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('🚨 Emergency Contact',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                            color: Color(0xFF166534))),
                    const SizedBox(height: 8),
                    _viewRow('Name',
                        '${medical['emergencyName']}${(medical['emergencyRelation'] ?? '').toString().isNotEmpty ? ' (${medical['emergencyRelation']})' : ''}'),
                    _viewRow('Phone', medical['emergencyPhone'] ?? ''),
                  ]),
                ),
              ],
              if ((medical['notes'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 8),
                _viewRow('Notes', medical['notes']),
              ],
            ]),

            // Skills
            if (skills.isNotEmpty)
              _viewCard('💻 Technical Skills', [
                Wrap(spacing: 8, runSpacing: 8, children: skills.map((sk) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(99)),
                  child: Text(sk, style: const TextStyle(
                      color: Color(0xFF2563EB), fontSize: 13, fontWeight: FontWeight.w600)),
                )).toList()),
              ]),

            // Projects
            _viewSection('🚀 Projects (${projects.length})',
                projects.isEmpty, 'No projects added',
                Column(children: projects.map(_projectViewCard).toList())),

            // Certifications
            _viewSection('🏅 Certifications (${certs.length})',
                certs.isEmpty, 'No certifications added',
                Column(children: certs.map(_certViewCard).toList())),

            // Hackathons
            _viewSection('⚡ Hackathons (${hackathons.length})',
                hackathons.isEmpty, 'No hackathons added',
                Column(children: hackathons.map(_hackViewCard).toList())),

            // Sports
            _viewSection('⚽ Sports & Activities (${sports.length})',
                sports.isEmpty, 'No sports added',
                Column(children: sports.map(_sportViewCard).toList())),

            // Career
            if (career.isNotEmpty)
              _viewCard('💼 Career Interests', [
                if (career['primary'] != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(career['primary'],
                        style: const TextStyle(color: Color(0xFF2563EB), fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ),
                if ((career['roles'] as List?)?.isNotEmpty == true)
                  _tagsViewRow('Preferred Roles', List<String>.from(career['roles'])),
                if ((career['companies'] as List?)?.isNotEmpty == true)
                  _tagsViewRow('Target Companies', List<String>.from(career['companies']),
                      tagBg: const Color(0xFFF0FDF4), tagText: const Color(0xFF166534)),
              ]),

            const SizedBox(height: 16),
          ]),
        ),
      ),
    ]);
  }

  // ── Item cards used inside student profile view ───────────────────────────

  Widget _projectViewCard(Map<String, dynamic> proj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 4,
          decoration: const BoxDecoration(color: Color(0xFF2563EB),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))),
        ),
        Padding(padding: const EdgeInsets.all(12),
          child: const Icon(Icons.rocket_launch_rounded, size: 20, color: Color(0xFF2563EB))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(proj['title'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B)))),
              if ((proj['techStack'] ?? '').toString().isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(99)),
                  child: Text(proj['techStack'], style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.w600)),
                ),
            ]),
            if ((proj['description'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(proj['description'], style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4)),
            ],
            if ((proj['link'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.link_rounded, size: 13, color: Color(0xFF2563EB)),
                const SizedBox(width: 4),
                Expanded(child: Text(proj['link'],
                    style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12), overflow: TextOverflow.ellipsis)),
              ]),
            ],
          ]),
        )),
      ]),
    );
  }

  Widget _certViewCard(Map<String, dynamic> c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 4,
          decoration: const BoxDecoration(color: Color(0xFF059669),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))),
        ),
        const Padding(padding: EdgeInsets.all(12),
          child: Text('🏅', style: TextStyle(fontSize: 20))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B))),
            if ((c['issuer'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.verified_rounded, size: 13, color: Color(0xFF059669)),
                const SizedBox(width: 4),
                Text(c['issuer'], style: const TextStyle(color: Color(0xFF059669), fontSize: 13, fontWeight: FontWeight.w500)),
              ]),
            ],
            if ((c['date'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(c['date'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ],
          ]),
        )),
        Padding(padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(8)),
            child: const Text('✓', style: TextStyle(color: Color(0xFF065F46), fontSize: 13, fontWeight: FontWeight.w700)),
          )),
      ]),
    );
  }

  Widget _hackViewCard(Map<String, dynamic> h) {
    final result = h['result'] ?? 'Participant';
    Color accentColor;
    Color badgeBg;
    Color badgeText;
    String emoji;
    switch (result) {
      case 'Winner':    accentColor = const Color(0xFFD97706); badgeBg = const Color(0xFFFEF3C7); badgeText = const Color(0xFF92400E); emoji = '🥇'; break;
      case 'Runner Up': accentColor = const Color(0xFF0369A1); badgeBg = const Color(0xFFE0F2FE); badgeText = const Color(0xFF0369A1); emoji = '🥈'; break;
      case 'Top 10':    accentColor = const Color(0xFF6B21A8); badgeBg = const Color(0xFFF3E8FF); badgeText = const Color(0xFF6B21A8); emoji = '🏆'; break;
      default:          accentColor = const Color(0xFF475569); badgeBg = const Color(0xFFF1F5F9); badgeText = const Color(0xFF475569); emoji = '⚡';
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 4,
          decoration: BoxDecoration(color: accentColor,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))),
        ),
        Padding(padding: const EdgeInsets.all(12),
          child: Text(emoji, style: const TextStyle(fontSize: 20))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B))),
            const SizedBox(height: 5),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                child: Text(result, style: TextStyle(color: badgeText, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              if ((h['date'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(h['date'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              ],
            ]),
            if ((h['prize'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.emoji_events_rounded, size: 14, color: Color(0xFF059669)),
                const SizedBox(width: 4),
                Text('Prize: ${h['prize']}',
                    style: const TextStyle(color: Color(0xFF059669), fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ],
            if ((h['certificateUrl'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFF2563EB)),
                const SizedBox(width: 4),
                const Text('Certificate uploaded',
                    style: TextStyle(color: Color(0xFF2563EB), fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ],
          ]),
        )),
      ]),
    );
  }

  Widget _sportViewCard(Map<String, dynamic> sp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 4,
          decoration: const BoxDecoration(color: Color(0xFF059669),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))),
        ),
        const Padding(padding: EdgeInsets.all(12),
          child: Text('⚽', style: TextStyle(fontSize: 20))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(sp['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B))),
            if ((sp['level'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.sports_rounded, size: 13, color: Color(0xFF059669)),
                const SizedBox(width: 4),
                Text(sp['level'], style: const TextStyle(color: Color(0xFF059669), fontSize: 13, fontWeight: FontWeight.w500)),
              ]),
            ],
            if ((sp['achievement'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.emoji_events_rounded, size: 13, color: Color(0xFFD97706)),
                const SizedBox(width: 4),
                Expanded(child: Text(sp['achievement'],
                    style: const TextStyle(color: Color(0xFFD97706), fontSize: 13, fontWeight: FontWeight.w500))),
              ]),
            ],
          ]),
        )),
      ]),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  Widget _viewSection(String title, bool isEmpty, String emptyText, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
        const SizedBox(height: 10),
        if (isEmpty)
          Row(children: [
            const Icon(Icons.add_circle_outline, size: 14, color: Color(0xFFCBD5E1)),
            const SizedBox(width: 6),
            Text(emptyText, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          ])
        else
          child,
      ]),
    );
  }

  Widget _medicalViewBlock(String label, List<String> tags, String emptyText,
      Color tagBg, Color tagText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF374151))),
        const SizedBox(height: 6),
        if (tags.isEmpty)
          Text(emptyText, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)))
        else
          Wrap(spacing: 8, runSpacing: 8, children: tags.map((t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(8)),
            child: Text(t, style: TextStyle(color: tagText, fontSize: 13, fontWeight: FontWeight.w500)),
          )).toList()),
      ]),
    );
  }

  Widget _statCard(String icon, String num, String label) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(num, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
      ]),
    );
  }

  Widget _studentCard(Map<String, dynamic> s) {
    final pct    = s['profileComplete'] as int? ?? 0;
    final skills = List<String>.from(s['skills'] ?? []);
    return GestureDetector(
      onTap: () => setState(() => _selectedStudent = s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Column(children: [
          Row(children: [
            CircleAvatar(backgroundColor: const Color(0xFF2563EB), radius: 20,
              child: Text((s['name'] ?? 'S')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              Text('${s['prn'] ?? ''} • ${s['branch'] ?? ''}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              Text(s['year'] ?? '',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            ])),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
          ]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Profile Completion',
                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            Text('$pct%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _pctColor(pct))),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct / 100, minHeight: 4,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation(_pctColor(pct)),
            ),
          ),
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: skills.take(3).map((sk) => Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6)),
              child: Text(sk, style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.w600)),
            )).toList()),
          ],
        ]),
      ),
    );
  }

  Widget _viewCard(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
        const SizedBox(height: 10),
        ...children,
      ]),
    );
  }

  Widget _viewRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 80,
          child: Text(label,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12))),
        Expanded(child: Text(value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                color: valueColor ?? const Color(0xFF1E293B)))),
      ]),
    );
  }

  Widget _tagsViewRow(String label, List<String> tags,
      {Color tagBg = const Color(0xFFF1F5F9), Color tagText = const Color(0xFF475569)}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 6, children: tags.map((t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(6)),
          child: Text(t, style: TextStyle(color: tagText, fontSize: 12)),
        )).toList()),
      ]),
    );
  }

  Widget _chipWhite(String text,
      {Color bg = Colors.transparent, Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg == Colors.transparent ? Colors.white.withOpacity(0.2) : bg,
        borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
// lib/screens/student_dashboard.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import 'edit_certifications_screen.dart';
import 'edit_hackathons_screen.dart';
import 'edit_sports_screen.dart';
import 'edit_skills_screen.dart';
import 'edit_career_screen.dart';
import 'edit_projects_screen.dart';
import 'medical_info_screen.dart';
import 'login_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final _profileService = ProfileService();
  final _authService = AuthService();
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final profile = await _profileService.getStudentProfile(uid);
      setState(() { _profile = profile; _loading = false; });
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  int get _pct => _profile?['profileComplete'] ?? 0;

  Color get _pctColor => _pct >= 80
      ? const Color(0xFF059669)
      : _pct >= 50 ? const Color(0xFFD97706) : const Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
      );
    }
    if (_profile == null) {
      return const Scaffold(body: Center(child: Text('Profile not found')));
    }

    final p = _profile!;
    final certs     = List<Map<String, dynamic>>.from(p['certifications'] ?? []);
    final hackathons= List<Map<String, dynamic>>.from(p['hackathons'] ?? []);
    final sports    = List<Map<String, dynamic>>.from(p['sports'] ?? []);
    final skills    = List<String>.from(p['skills'] ?? []);
    final career    = Map<String, dynamic>.from(p['careerInterests'] ?? {});
    final medical   = Map<String, dynamic>.from(p['medical'] ?? {});
    final projects  = List<Map<String, dynamic>>.from(p['projects'] ?? []);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: SafeArea(
        child: Column(children: [
          // ── Top bar ──────────────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              const Icon(Icons.school_rounded, color: Color(0xFF2563EB), size: 22),
              const SizedBox(width: 8),
              const Text('CampusProfile',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              CircleAvatar(
                backgroundColor: const Color(0xFF2563EB), radius: 16,
                child: Text((p['name'] as String? ?? 'S')[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _signOut,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Sign Out',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ),
              ),
            ]),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(children: [

                  // ── Profile header ────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text((p['name'] as String? ?? 'S')[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p['name'] ?? '',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('${p['prn'] ?? ''} • ${p['branch'] ?? ''}',
                            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12)),
                        const SizedBox(height: 8),
                        Row(children: [
                          _badge(p['year'] ?? ''),
                          const SizedBox(width: 8),
                          _badge('$_pct% Complete', bg: Colors.white, textColor: _pctColor),
                        ]),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: _pct / 100,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 5,
                          ),
                        ),
                      ])),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // ── Contact ───────────────────────────────────────────────
                  _infoCard('📋 Contact Information', [
                    _infoRow('Email', p['email'] ?? ''),
                    _infoRow('Mobile', p['mobile'] ?? ''),
                    _infoRow('PRN', p['prn'] ?? ''),
                  ]),

                  // ── Academic ──────────────────────────────────────────────
                  _infoCard('📚 Academic Summary', [
                    _infoRow('Department', p['branch'] ?? ''),
                    _infoRow('Year', p['year'] ?? ''),
                  ]),

                  // ── Medical ───────────────────────────────────────────────
                  _sectionCard(
                    title: '🏥 Medical Information',
                    onAdd: () => _navigateTo(MedicalInfoScreen(
                      medical: medical,
                      onSave: (m) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'medical': m});
                        _loadProfile();
                      },
                    )),
                    addLabel: medical.isNotEmpty ? 'Edit' : '+ Add',
                    child: _buildMedicalContent(medical),
                  ),

                  // ── Skills ────────────────────────────────────────────────
                  _sectionCard(
                    title: '💻 Technical Skills',
                    onAdd: () => _navigateTo(EditSkillsScreen(
                      skills: skills,
                      onSave: (s) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'skills': s});
                        _loadProfile();
                      },
                    )),
                    addLabel: '+ Add',
                    child: skills.isEmpty
                        ? _emptyState('Add your technical skills')
                        : Wrap(
                            spacing: 8, runSpacing: 8,
                            children: skills.map((s) => _pill(s,
                                bg: const Color(0xFFEFF6FF),
                                fg: const Color(0xFF2563EB))).toList(),
                          ),
                  ),

                  // ── Career ────────────────────────────────────────────────
                  _sectionCard(
                    title: '💼 Career Interests',
                    onAdd: () => _navigateTo(EditCareerScreen(
                      career: career,
                      onSave: (c) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'careerInterests': c});
                        _loadProfile();
                      },
                    )),
                    addLabel: career.isNotEmpty ? 'Edit' : '+ Add',
                    child: career.isEmpty
                        ? _emptyState('Add your career interests')
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (career['primary'] != null)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(career['primary'],
                                    style: const TextStyle(color: Color(0xFF2563EB),
                                        fontSize: 14, fontWeight: FontWeight.w600)),
                              ),
                            if ((career['roles'] as List?)?.isNotEmpty == true)
                              _tagsRow('Preferred Roles', List<String>.from(career['roles'])),
                            if ((career['companies'] as List?)?.isNotEmpty == true)
                              _tagsRow('Target Companies', List<String>.from(career['companies']),
                                  tagColor: const Color(0xFFF0FDF4),
                                  textColor: const Color(0xFF166534)),
                          ]),
                  ),

                  // ── Projects ──────────────────────────────────────────────
                  _sectionCard(
                    title: '🚀 Projects (${projects.length})',
                    onAdd: () => _navigateTo(EditProjectsScreen(
                      projects: projects,
                      onSave: (pr) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'projects': pr});
                        _loadProfile();
                      },
                    )),
                    addLabel: '+ Add',
                    child: projects.isEmpty
                        ? _emptyState('Add your projects')
                        : Column(children: projects.map(_projectCard).toList()),
                  ),

                  // ── Certifications ────────────────────────────────────────
                  _sectionCard(
                    title: '🏅 Certifications (${certs.length})',
                    onAdd: () => _navigateTo(EditCertificationsScreen(
                      certifications: certs,
                      onSave: (c) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'certifications': c});
                        _loadProfile();
                      },
                    )),
                    addLabel: '+ Add',
                    child: certs.isEmpty
                        ? _emptyState('Add your certifications')
                        : Column(children: certs.map(_certCard).toList()),
                  ),

                  // ── Hackathons ────────────────────────────────────────────
                  _sectionCard(
                    title: '⚡ Hackathons (${hackathons.length})',
                    onAdd: () => _navigateTo(EditHackathonsScreen(
                      hackathons: hackathons,
                      onSave: (h) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'hackathons': h});
                        _loadProfile();
                      },
                    )),
                    addLabel: '+ Add',
                    child: hackathons.isEmpty
                        ? _emptyState('Add your hackathon participations')
                        : Column(children: hackathons.map(_hackCard).toList()),
                  ),

                  // ── Sports ────────────────────────────────────────────────
                  _sectionCard(
                    title: '⚽ Sports & Activities (${sports.length})',
                    onAdd: () => _navigateTo(EditSportsScreen(
                      sports: sports,
                      onSave: (s) async {
                        await _profileService.updateStudentProfile(
                            FirebaseAuth.instance.currentUser!.uid, {'sports': s});
                        _loadProfile();
                      },
                    )),
                    addLabel: '+ Add',
                    child: sports.isEmpty
                        ? _emptyState('Add your sports & activities')
                        : Column(children: sports.map(_sportCard).toList()),
                  ),

                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── Medical content — FIXED font sizes to match rest of app ───────────────
  Widget _buildMedicalContent(Map<String, dynamic> medical) {
    if (medical.isEmpty) {
      return _emptyState('Add medical information');
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      // Blood type — prominent tile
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
                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
            Text(
              (medical['bloodType'] ?? '').toString().isNotEmpty
                  ? medical['bloodType'] : 'Not set — tap Edit to add',
              style: TextStyle(
                fontSize: 20,        // ← prominent, matches header sizes
                fontWeight: FontWeight.bold,
                color: (medical['bloodType'] ?? '').toString().isNotEmpty
                    ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
              ),
            ),
          ]),
        ]),
      ),

      // Allergies
      _medicalBlock(
        icon: '⚠️',
        label: 'Allergies',
        tags: List<String>.from(medical['allergies'] ?? []),
        emptyText: 'No allergies added',
        tagBg: const Color(0xFFFEF9C3),
        tagText: const Color(0xFF854D0E),
      ),

      // Conditions
      _medicalBlock(
        icon: '🫀',
        label: 'Medical Conditions',
        tags: List<String>.from(medical['conditions'] ?? []),
        emptyText: 'No conditions added',
        tagBg: const Color(0xFFFFF7ED),
        tagText: const Color(0xFFC2410C),
      ),

      // Medications
      _medicalBlock(
        icon: '💊',
        label: 'Medications',
        tags: List<String>.from(medical['medications'] ?? []),
        emptyText: 'No medications added',
        tagBg: const Color(0xFFEFF6FF),
        tagText: const Color(0xFF1D4ED8),
      ),

      // Emergency contact
      const SizedBox(height: 4),
      if ((medical['emergencyName'] ?? '').toString().isNotEmpty)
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
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
            const SizedBox(height: 8),
            _infoRow('Name',
                '${medical['emergencyName']}${(medical['emergencyRelation'] ?? '').toString().isNotEmpty ? ' (${medical['emergencyRelation']})' : ''}'),
            _infoRow('Phone', medical['emergencyPhone'] ?? ''),
          ]),
        )
      else
        Row(children: const [
          Icon(Icons.add_circle_outline, size: 14, color: Color(0xFFCBD5E1)),
          SizedBox(width: 6),
          Text('No emergency contact added',
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
        ]),

      if ((medical['notes'] ?? '').toString().isNotEmpty) ...[
        const SizedBox(height: 10),
        _infoRow('Notes', medical['notes']),
      ],
    ]);
  }

  // ── Consistent card widgets ───────────────────────────────────────────────

  // Project card — icon accent on left
  Widget _projectCard(Map<String, dynamic> proj) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left accent bar
        Container(
          width: 4,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF2563EB),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.rocket_launch_rounded, size: 15, color: Color(0xFF2563EB)),
                const SizedBox(width: 6),
                Expanded(child: Text(proj['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                        color: Color(0xFF1E293B)))),
                if ((proj['techStack'] ?? '').toString().isNotEmpty)
                  _pill(proj['techStack'],
                      bg: const Color(0xFFEFF6FF), fg: const Color(0xFF2563EB), small: true),
              ]),
              if ((proj['description'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(proj['description'],
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4)),
              ],
              if ((proj['link'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.link_rounded, size: 13, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  Expanded(child: Text(proj['link'],
                      style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12),
                      overflow: TextOverflow.ellipsis)),
                ]),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  // Cert card — green accent
  Widget _certCard(Map<String, dynamic> c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 4,
          decoration: const BoxDecoration(
            color: Color(0xFF059669),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: const Text('🏅', style: TextStyle(fontSize: 22)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                      color: Color(0xFF1E293B))),
              if ((c['issuer'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.verified_rounded, size: 13, color: Color(0xFF059669)),
                  const SizedBox(width: 4),
                  Text(c['issuer'],
                      style: const TextStyle(color: Color(0xFF059669), fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ]),
              ],
              if ((c['date'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 4),
                  Text(c['date'],
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ]),
              ],
              if ((c['url'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.open_in_new_rounded, size: 12, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  const Text('View Certificate',
                      style: TextStyle(color: Color(0xFF2563EB), fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ],
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(8)),
            child: const Text('✓',
                style: TextStyle(color: Color(0xFF065F46), fontSize: 13, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  // Hackathon card — coloured accent + certificate link
  Widget _hackCard(Map<String, dynamic> h) {
    final result = h['result'] ?? 'Participant';
    Color accentColor;
    Color badgeBg;
    Color badgeText;
    String emoji;
    switch (result) {
      case 'Winner':
        accentColor = const Color(0xFFD97706);
        badgeBg = const Color(0xFFFEF3C7);
        badgeText = const Color(0xFF92400E);
        emoji = '🥇';
        break;
      case 'Runner Up':
        accentColor = const Color(0xFF0369A1);
        badgeBg = const Color(0xFFE0F2FE);
        badgeText = const Color(0xFF0369A1);
        emoji = '🥈';
        break;
      case 'Top 10':
        accentColor = const Color(0xFF6B21A8);
        badgeBg = const Color(0xFFF3E8FF);
        badgeText = const Color(0xFF6B21A8);
        emoji = '🏆';
        break;
      default:
        accentColor = const Color(0xFF475569);
        badgeBg = const Color(0xFFF1F5F9);
        badgeText = const Color(0xFF475569);
        emoji = '⚡';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Coloured left accent
        Container(
          width: 4,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(h['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                      color: Color(0xFF1E293B))),
              const SizedBox(height: 6),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                  child: Text(result,
                      style: TextStyle(color: badgeText, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                if ((h['date'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 3),
                  Text(h['date'],
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ],
              ]),
              if ((h['prize'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 5),
                Row(children: [
                  const Icon(Icons.emoji_events_rounded, size: 14, color: Color(0xFF059669)),
                  const SizedBox(width: 4),
                  Text('Prize: ${h['prize']}',
                      style: const TextStyle(color: Color(0xFF059669), fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ],
              // ── Certificate link / upload indicator ──────────────────────
              if ((h['certificateUrl'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  const Text('Certificate uploaded',
                      style: TextStyle(color: Color(0xFF2563EB), fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ]),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  // Sport card — teal accent
  Widget _sportCard(Map<String, dynamic> s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 4,
          decoration: const BoxDecoration(
            color: Color(0xFF059669),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: const Text('⚽', style: TextStyle(fontSize: 22)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                      color: Color(0xFF1E293B))),
              if ((s['level'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.sports_rounded, size: 13, color: Color(0xFF059669)),
                  const SizedBox(width: 4),
                  Text(s['level'],
                      style: const TextStyle(color: Color(0xFF059669), fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ]),
              ],
              if ((s['achievement'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.emoji_events_rounded, size: 13, color: Color(0xFFD97706)),
                  const SizedBox(width: 4),
                  Expanded(child: Text(s['achievement'],
                      style: const TextStyle(color: Color(0xFFD97706), fontSize: 13,
                          fontWeight: FontWeight.w500))),
                ]),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
        .then((_) => _loadProfile());
  }

  Widget _badge(String text, {Color bg = Colors.transparent, Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg == Colors.transparent ? Colors.white.withOpacity(0.2) : bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _pill(String text,
      {required Color bg, required Color fg, bool small = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: small ? 8 : 12, vertical: small ? 3 : 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text,
          style: TextStyle(
              color: fg,
              fontSize: small ? 11 : 13,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _infoCard(String title, List<Widget> rows) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          ...rows,
        ]),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required VoidCallback onAdd,
    required String addLabel,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B))),
            ),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(addLabel,
                    style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }

  // infoRow — font 13 everywhere, consistent with rest of app
  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 95,
          child: Text(label,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  color: valueColor ?? const Color(0xFF1E293B),
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }

  // Medical block — FIXED: label 13, tags 13
  Widget _medicalBlock({
    required String icon,
    required String label,
    required List<String> tags,
    required String emptyText,
    required Color tagBg,
    required Color tagText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$icon  $label',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                color: Color(0xFF374151))),
        const SizedBox(height: 6),
        if (tags.isEmpty)
          Row(children: [
            const Icon(Icons.add_circle_outline, size: 14, color: Color(0xFFCBD5E1)),
            const SizedBox(width: 6),
            Text(emptyText,
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
          ])
        else
          Wrap(spacing: 8, runSpacing: 8, children: tags.map((t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(8)),
            child: Text(t,
                style: TextStyle(color: tagText, fontSize: 13, fontWeight: FontWeight.w500)),
          )).toList()),
      ]),
    );
  }

  Widget _tagsRow(String label, List<String> tags,
      {Color tagColor = const Color(0xFFF1F5F9),
      Color textColor = const Color(0xFF475569)}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        Wrap(spacing: 8, runSpacing: 8, children: tags.map((t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: tagColor, borderRadius: BorderRadius.circular(8)),
          child: Text(t,
              style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500)),
        )).toList()),
      ]),
    );
  }

  Widget _emptyState(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        const Icon(Icons.add_circle_outline, size: 15, color: Color(0xFFCBD5E1)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
      ]),
    );
  }
}
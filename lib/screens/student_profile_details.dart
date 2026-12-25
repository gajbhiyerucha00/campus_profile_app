// lib/screens/student_profile_detail.dart
// Full profile view — accessible ONLY by teachers when tapping a student card

import 'package:flutter/material.dart';

class StudentProfileDetail extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> studentData;

  const StudentProfileDetail({super.key, required this.uid, required this.studentData});

  @override
  Widget build(BuildContext context) {
    final name = studentData['name'] ?? 'Unknown';
    final prn = studentData['prn'] ?? '';
    final branch = studentData['branch'] ?? '';
    final year = studentData['year'] ?? '';
    final email = studentData['email'] ?? '';
    final mobile = studentData['mobile'] ?? '';
    final skills = List<String>.from(studentData['skills'] ?? []);
    final certs = List.from(studentData['certifications'] ?? []);
    final hackathons = List.from(studentData['hackathons'] ?? []);
    final sports = List.from(studentData['sports'] ?? []);
    final profileComplete = studentData['profileComplete'] ?? 0;
    final interests = studentData['careerInterests'] as Map? ?? {};
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // Profile header banner (matches screenshot 3)
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF2563EB),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Avatar
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                          ),
                          child: Center(
                            child: Text(initial,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                              Text('$prn • $branch',
                                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _headerBadge(year),
                                  const SizedBox(width: 8),
                                  _headerBadge('$profileComplete% Complete',
                                      color: profileComplete >= 80
                                          ? const Color(0xFF16A34A)
                                          : const Color(0xFFEAB308)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                label: const Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 13)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Download Resume',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column
                  SizedBox(
                    width: 260,
                    child: Column(
                      children: [
                        // Contact info (matches screenshot)
                        _buildCard(
                          title: 'Contact Information',
                          child: Column(
                            children: [
                              _buildContactRow(Icons.email_outlined, 'Email', email),
                              const Divider(height: 20, color: Color(0xFFF1F5F9)),
                              _buildContactRow(Icons.phone_outlined, 'Phone', mobile),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Academic summary
                        _buildCard(
                          title: 'Academic Summary',
                          child: Column(
                            children: [
                              _buildContactRow(Icons.account_tree_outlined, 'Department', branch),
                              const Divider(height: 20, color: Color(0xFFF1F5F9)),
                              _buildContactRow(Icons.calendar_today_outlined, 'Current Year', year),
                              const Divider(height: 20, color: Color(0xFFF1F5F9)),
                              _buildContactRow(Icons.numbers_rounded, 'PRN', prn),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Career Interests (matches screenshot 4)
                        if (interests.isNotEmpty)
                          _buildCard(
                            title: 'Career Interests',
                            icon: Icons.work_outline_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (interests['primary'] != null) ...[
                                  const Text('Primary Interest',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(interests['primary'],
                                        style: const TextStyle(
                                            color: Color(0xFF2563EB), fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                if (interests['roles'] != null) ...[
                                  const Text('Preferred Roles',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: List<String>.from(interests['roles']).map((r) =>
                                        _buildOutlineChip(r, const Color(0xFF1E293B))).toList(),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                if (interests['companies'] != null) ...[
                                  const Text('Target Companies',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: List<String>.from(interests['companies']).map((c) =>
                                        _buildOutlineChip(c, const Color(0xFF16A34A))).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        // Technical Skills (matches screenshot 4)
                        if (skills.isNotEmpty)
                          _buildCard(
                            title: 'Technical Skills',
                            icon: Icons.code_rounded,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: skills.map((s) =>
                                  _buildChip(s, const Color(0xFF2563EB))).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Right column
                  Expanded(
                    child: Column(
                      children: [
                        // Certifications (matches screenshot 3)
                        _buildCard(
                          title: 'Certifications (${certs.length})',
                          icon: Icons.workspace_premium_rounded,
                          child: certs.isEmpty
                              ? _emptyState('No certifications added yet')
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 2.2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemCount: certs.length,
                                  itemBuilder: (_, i) {
                                    final cert = certs[i] is Map ? certs[i] as Map : {};
                                    return _buildCertCard(
                                      cert['title'] ?? 'Certificate',
                                      cert['issuer'] ?? '',
                                      cert['date'] ?? '',
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 16),
                        // Hackathons
                        _buildCard(
                          title: 'Hackathons (${hackathons.length})',
                          icon: Icons.emoji_events_rounded,
                          iconColor: const Color(0xFF7C3AED),
                          child: hackathons.isEmpty
                              ? _emptyState('No hackathons added yet')
                              : Column(
                                  children: hackathons.asMap().entries.map((e) {
                                    final h = e.value is Map ? e.value as Map : {};
                                    return _buildListTile(
                                      h['name'] ?? 'Hackathon',
                                      h['position'] ?? '',
                                      const Color(0xFF7C3AED),
                                      e.key < hackathons.length - 1,
                                    );
                                  }).toList(),
                                ),
                        ),
                        const SizedBox(height: 16),
                        // Sports
                        _buildCard(
                          title: 'Sports & Activities (${sports.length})',
                          icon: Icons.sports_rounded,
                          iconColor: const Color(0xFFEA580C),
                          child: sports.isEmpty
                              ? _emptyState('No sports activities added yet')
                              : Column(
                                  children: sports.asMap().entries.map((e) {
                                    final s = e.value is Map ? e.value as Map : {};
                                    return _buildListTile(
                                      s['sport'] ?? 'Sport',
                                      s['level'] ?? '',
                                      const Color(0xFFEA580C),
                                      e.key < sports.length - 1,
                                    );
                                  }).toList(),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerBadge(String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color != null ? color.withOpacity(0.15) : Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: color != null ? Border.all(color: color.withOpacity(0.3)) : null,
      ),
      child: Text(label,
          style: TextStyle(
              color: color ?? Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildCard({
    required String title,
    required Widget child,
    IconData icon = Icons.info_outline_rounded,
    Color iconColor = const Color(0xFF2563EB),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF94A3B8), size: 18),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
            Text(value.isNotEmpty ? value : '—',
                style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildCertCard(String title, String issuer, String date) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B)),
                    overflow: TextOverflow.ellipsis),
              ),
              const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 16),
            ],
          ),
          const SizedBox(height: 2),
          Text(issuer, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          Text(date, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          const SizedBox(height: 4),
          const Text('View Certificate',
              style: TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildListTile(String title, String subtitle, Color color, bool showDivider) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.star_rounded, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              ],
            ),
          ],
        ),
        if (showDivider) const Divider(height: 20, color: Color(0xFFF1F5F9)),
      ],
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildOutlineChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }

  Widget _emptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(msg, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
      ),
    );
  }
}

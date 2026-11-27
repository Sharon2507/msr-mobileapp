
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../mock_data/mock_reporter.dart';
import '../role_selection/role_selection_screen.dart';
import '../../core/utils/localization.dart';
import '../../providers/registration_provider.dart';
import 'profile_photo_capture_screen.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  final bool isReporter;
  final String? reporterId;

  const ProfileScreen({
    super.key,
    this.isReporter = false,
    this.reporterId,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String displayName;

  @override
  void initState() {
    super.initState();
    displayName = mockReporter.name;
  }

  void _editProfile() {
    final controller = TextEditingController(text: displayName);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Edit Profile')),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
          child: Text(context.tr('Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;

              setState(() {
                displayName = controller.text.trim();
              });

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.tr('Profile updated successfully')),
                ),
              );
            },
            child: Text(context.tr('Save')),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfilePhoto() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePhotoCaptureScreen()),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('End Shift / Logout?')),
        content: Text(context.tr('You will return to role selection.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('Cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const RoleSelectionScreen(),
                ),
                (route) => false,
              );
            },
            child: Text(context.tr('Logout')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<RegistrationProvider>();
    final profilePhoto = profile.profilePhotoBytes;
    final profilePhotoUrl = profile.profilePhotoUrl;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.navy,
                  backgroundImage: profilePhoto != null
                      ? MemoryImage(profilePhoto)
                      : profilePhotoUrl != null
                          ? NetworkImage(profilePhotoUrl)
                          : null,
                  child: profilePhoto == null && profilePhotoUrl == null
                      ? const Icon(Icons.person, size: 48, color: Colors.white)
                      : null,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Material(
                    color: AppColors.red,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _editProfilePhoto,
                      child: const Padding(
                        padding: EdgeInsets.all(7),
                        child: Icon(Icons.camera_alt, size: 17, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(context.tr(mockReporter.role)),
                  const SizedBox(height: 5),
                  Text(
                    '${widget.reporterId?.isNotEmpty == true ? widget.reporterId : 'REP1029'} • ${context.tr('ACTIVE BUREAU ID')}',
                    style: TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        _Info(
          icon: Icons.location_on,
          label: context.tr('Location'),
          value: context.tr(mockReporter.district),
        ),

        _Info(
          icon: Icons.badge,
          label: context.tr('Beat / Desk'),
          value: context.tr('Bureau Field Journalism & Civic Investigative Reporting'),
        ),

        _Info(
          icon: Icons.email_outlined,
          label: context.tr('Email'),
          value: mockReporter.email,
        ),

        _Info(
          icon: Icons.phone,
          label: context.tr('Mobile'),
          value: mockReporter.mobile,
        ),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.greenSoft,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                context.tr('🟢 Shift Status: Active'),
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                context.tr('Desk Synchronized'),
                style: TextStyle(color: AppColors.green),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        Text(
          context.tr('News Filing Statistics'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          context.tr('Current District Reporting Cycle (Q1)'),
          style: TextStyle(color: AppColors.muted),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Total stories',
                value: '42',
                icon: Icons.article,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: 'Published',
                value: '31',
                icon: Icons.check_circle,
                color: AppColors.green,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'In review',
                value: '8',
                icon: Icons.pending,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                label: 'Re-file',
                value: '3',
                icon: Icons.cancel,
                color: AppColors.red,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Text(
          context.tr('Approval Rate • 73.8%'),
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: const LinearProgressIndicator(
            value: 0.738,
            minHeight: 10,
            color: AppColors.green,
            backgroundColor: AppColors.amberSoft,
          ),
        ),

        const SizedBox(height: 14),

        Text(context.tr('🏆 Bureau Ranking: Top 5 in District • +4.2% MoM')),

        const SizedBox(height: 18),

        Text(
          context.tr('Accreditations & Bureau Inventory'),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        _Info(
          icon: Icons.badge_outlined,
          label: context.tr('Press Accreditation ID'),
          value: context.tr('AP-IPR-VZ-8921 • Valid Dec 2026'),
        ),

        _Info(
          icon: Icons.apartment,
          label: context.tr('Assigned Mandal Desk'),
          value: context.tr('Vizianagaram Municipal Ward Circle 1–4'),
        ),

        _Info(
          icon: Icons.mic,
          label: context.tr('Equipment Issued'),
          value: context.tr('MSR Mic Flag #14 • 4K Mobile Broadcast Rig'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _editProfile,
          icon: const Icon(Icons.edit),
          label: Text(context.tr('Edit Profile')),
        ),

        TextButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: Text(context.tr('Logout / End Shift')),
        ),

        const SizedBox(height: 15),

        Center(
          child: Text(
            context.tr('MSR News Network • Regional Operations Cell\n'
            'Encrypted Field Journalist Dispatch Link v4.8'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Info({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: AppColors.navy,
      ),
      title: Text(
        context.tr(label),
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
        ),
      ),
      subtitle: Text(
        context.tr(value),
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              context.tr(label),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/storage/settings_notifier.dart';
import '../../auth/state/auth_notifier.dart';
import '../../catalogue/state/catalogue_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickProfilePhoto(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;

    if (status.isPermanentlyDenied) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Camera permission required'),
          content: const Text('Enable camera access in system settings to set your avatar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      return;
    }

    if (!status.isGranted) return;

    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked == null || !context.mounted) return;

    // R32: Copy from temporary picker path into getApplicationDocumentsDirectory()
    final docsDir = await getApplicationDocumentsDirectory();
    final savedFile = await File(picked.path).copy(
      '${docsDir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    if (!context.mounted) return;
    await context.read<SettingsNotifier>().setProfilePhotoPath(savedFile.path);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final photoPath = settings.profilePhotoPath;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: GestureDetector(
            onTap: () => _pickProfilePhoto(context),
            child: CircleAvatar(
              radius: 40,
              backgroundImage: photoPath != null && File(photoPath).existsSync()
                  ? FileImage(File(photoPath))
                  : null,
              child: photoPath == null ? const Icon(Icons.camera_alt, size: 32) : null,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Dark Mode'),
          value: settings.isDarkMode,
          onChanged: (v) => context.read<SettingsNotifier>().setDarkMode(v),
        ),
        ListTile(
          title: const Text('Default Level Filter'),
          trailing: DropdownButton<String>(
            value: settings.defaultLevel,
            items: const ['All', 'Beginner', 'Intermediate', 'Advanced']
                .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                .toList(),
            onChanged: (lvl) {
              if (lvl == null) return;
              context.read<SettingsNotifier>().setDefaultLevel(lvl);
              context.read<CatalogueNotifier>().load(level: lvl);
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About CourseApp'),
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await context.read<AuthNotifier>().signOut();
            if (!context.mounted) return;
            Navigator.of(context).pushReplacementNamed(AppRoutes.login);
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out'),
        ),
      ],
    );
  }
}

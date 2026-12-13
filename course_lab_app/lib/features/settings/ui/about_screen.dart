
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionText = info == null
              ? 'Loading...'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(title: const Text('Version'), subtitle: Text(versionText)),
              ListTile(title: const Text('Build Mode'), subtitle: Text(_buildMode)),
              const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
              const ListTile(title: Text('API Host'), subtitle: Text(Env.host)),
              ListTile(
                title: const Text('Data Source'),
                subtitle: Text(Env.useFakes ? 'Local Fake Repositories' : 'Live REST API'),
              ),
              ListTile(
                title: const Text('Open Source Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(context: context),
              ),
            ],
          );
        },
      ),
    );
  }
}
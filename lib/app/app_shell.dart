import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'constants/assets.dart';
import '../../shared/widgets/verbum_top_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    required this.body,
    required this.bottomNavigationBar,
    required this.onSearch,
    required this.profilePhotoPath,
    this.showSaveAction = false,
    this.onSave,
    super.key,
  });

  final Widget body;
  final Widget bottomNavigationBar;
  final VoidCallback onSearch;
  final ValueListenable<String?> profilePhotoPath;
  final bool showSaveAction;
  final Future<bool> Function()? onSave;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(VerbumTopBar.height),
        child: ValueListenableBuilder<String?>(
          valueListenable: profilePhotoPath,
          builder: (context, photoPath, _) => VerbumTopBar(
            logoAsset: AppAssets.logo,
            onSearch: onSearch,
            profilePhotoPath: photoPath,
            showSaveAction: showSaveAction,
            onSave: onSave,
          ),
        ),
      ),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

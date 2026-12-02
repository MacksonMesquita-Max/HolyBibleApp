import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/app/constants/assets.dart';
import 'package:verbum/shared/widgets/verbum_top_bar.dart';

void main() {
  testWidgets('miniatura da barra acompanha a foto de perfil atual', (
    tester,
  ) async {
    final profilePhotoPath = ValueNotifier<String?>(null);
    addTearDown(profilePhotoPath.dispose);

    final photoPath = await tester.runAsync<String>(() async {
      final directory = await Directory.systemTemp.createTemp(
        'verbum-profile-widget-',
      );
      final f = File('${directory.path}${Platform.pathSeparator}avatar.png');
      await f.writeAsBytes(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j10kAAAAASUVORK5CYII=',
        ),
      );
      return f.path;
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: VerbumTopBar(
            logoAsset: AppAssets.logo,
            onSearch: () {},
            profilePhotoPath: profilePhotoPath.value,
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pump();

    var avatar = tester.widget<CircleAvatar>(
      find.byKey(const ValueKey('top-bar-profile-avatar')),
    );
    expect(avatar.backgroundImage, isNull);

    profilePhotoPath.value = photoPath;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: VerbumTopBar(
            logoAsset: AppAssets.logo,
            onSearch: () {},
            profilePhotoPath: profilePhotoPath.value,
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pump();

    avatar = tester.widget<CircleAvatar>(
      find.byKey(const ValueKey('top-bar-profile-avatar')),
    );
    expect(avatar.backgroundImage, isA<FileImage>());
    expect((avatar.backgroundImage! as FileImage).file.path, photoPath);
  });
}

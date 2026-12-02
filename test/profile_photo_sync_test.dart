import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbum/app/app_shell.dart';

void main() {
  testWidgets('miniatura da barra acompanha a foto de perfil atual', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp(
      'verbum-profile-widget-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final photo = File('${directory.path}${Platform.pathSeparator}avatar.png');
    await photo.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j10kAAAAASUVORK5CYII=',
      ),
    );
    final profilePhotoPath = ValueNotifier<String?>(null);
    addTearDown(profilePhotoPath.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          body: const SizedBox.shrink(),
          bottomNavigationBar: const SizedBox.shrink(),
          onSearch: () {},
          profilePhotoPath: profilePhotoPath,
        ),
      ),
    );
    await tester.pump();

    var avatar = tester.widget<CircleAvatar>(
      find.byKey(const ValueKey('top-bar-profile-avatar')),
    );
    expect(avatar.backgroundImage, isNull);

    profilePhotoPath.value = photo.path;
    await tester.pump();

    avatar = tester.widget<CircleAvatar>(
      find.byKey(const ValueKey('top-bar-profile-avatar')),
    );
    expect(avatar.backgroundImage, isA<FileImage>());
    expect((avatar.backgroundImage! as FileImage).file.path, photo.path);
  });
}

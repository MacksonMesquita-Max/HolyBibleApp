import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ProfileAvatarPicker extends StatefulWidget {
  const ProfileAvatarPicker({super.key});

  @override
  State<ProfileAvatarPicker> createState() => _ProfileAvatarPickerState();
}

class _ProfileAvatarPickerState extends State<ProfileAvatarPicker> {
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _profilePhoto;
  bool _isPickingPhoto = false;

  Future<void> _pickProfilePhoto() async {
    if (_isPickingPhoto) return;

    setState(() => _isPickingPhoto = true);
    try {
      final photo = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (photo != null && mounted) {
        setState(() => _profilePhoto = photo);
      }
    } on MissingPluginException {
      _showPickerError();
    } on PlatformException {
      _showPickerError();
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  void _showPickerError() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Não foi possível abrir a galeria. Tente novamente.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: 'Selecionar foto de perfil',
      child: Semantics(
        button: true,
        label: 'Selecionar foto de perfil',
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: _isPickingPhoto ? null : _pickProfilePhoto,
            customBorder: const CircleBorder(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 88,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage: _profilePhoto == null
                      ? null
                      : FileImage(File(_profilePhoto!.path)),
                  child: _profilePhoto == null
                      ? Icon(
                          Icons.person_outline_rounded,
                          size: 88,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
                Positioned(
                  right: 2,
                  bottom: 4,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: theme.colorScheme.primary,
                    child: Icon(
                      _isPickingPhoto
                          ? Icons.hourglass_top_rounded
                          : Icons.add_a_photo_outlined,
                      size: 21,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ProfileAvatarPicker extends StatefulWidget {
  const ProfileAvatarPicker({
    required this.profilePhotoPath,
    required this.onPhotoSelected,
    super.key,
  });

  final String? profilePhotoPath;
  final Future<void> Function(String sourcePath) onPhotoSelected;

  @override
  State<ProfileAvatarPicker> createState() => _ProfileAvatarPickerState();
}

class _ProfileAvatarPickerState extends State<ProfileAvatarPicker> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isPickingPhoto = false;

  Future<void> _pickProfilePhoto() async {
    if (_isPickingPhoto) return;

    setState(() => _isPickingPhoto = true);
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (photo != null && mounted) {
        await widget.onPhotoSelected(photo.path);
      }
    } on MissingPluginException {
      _showPhotoError();
    } on PlatformException {
      _showPhotoError();
    } catch (_) {
      _showPhotoError();
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  void _showPhotoError() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Não foi possível atualizar a foto de perfil.'),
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
                  backgroundImage: widget.profilePhotoPath == null
                      ? null
                      : FileImage(File(widget.profilePhotoPath!)),
                  child: widget.profilePhotoPath == null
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

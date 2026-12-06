import 'package:flutter/material.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({
    required this.onPressed,
    this.tooltip = 'Voltar',
    super.key,
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
    );
  }
}

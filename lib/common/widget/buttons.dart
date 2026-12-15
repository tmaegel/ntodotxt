import 'package:material_ui/material_ui.dart';

class CloseIconButton extends StatelessWidget {
  const CloseIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      alignment: Alignment.centerRight,
      icon: const Icon(Icons.clear),
      onPressed: () => Navigator.of(context).pop(),
    );
  }
}

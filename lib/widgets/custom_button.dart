import 'package:material_ui/material_ui.dart';

import 'loading_widget.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double width;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = double.infinity,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: isLoading
            ? ElevatedButton.styleFrom(
                disabledBackgroundColor: primary.withValues(alpha: 0.7),
                disabledForegroundColor: Colors.white,
              )
            : null,
        child: isLoading
            ? const LoadingWidget(size: 22, color: Colors.white)
            : Text(text),
      ),
    );
  }
}

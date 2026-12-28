import 'package:material_ui/material_ui.dart';

/// Reusable loading indicator for async operations (e.g. API requests).
/// Optionally shows a short [message] below the spinner.
///
/// Pass a compact [size] to use it inline (for example inside a button).
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    this.message,
    this.size,
    this.color,
  });

  final String? message;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Widget indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: size == null ? 4 : 2.5,
        color: color,
      ),
    );

    if (message == null) {
      return Center(child: indicator);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: 12),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

/// Llama a [onSignal] cada vez que [signal] avisa (p. ej. al terminar una
/// carrera), para que una pestaña que sigue viva vuelva a cargar sus datos.
class ReloadOnSignal extends StatefulWidget {
  final Listenable? signal;
  final VoidCallback onSignal;
  final Widget child;

  const ReloadOnSignal({
    super.key,
    required this.signal,
    required this.onSignal,
    required this.child,
  });

  @override
  State<ReloadOnSignal> createState() => _ReloadOnSignalState();
}

class _ReloadOnSignalState extends State<ReloadOnSignal> {
  @override
  void initState() {
    super.initState();
    widget.signal?.addListener(_notify);
  }

  @override
  void didUpdateWidget(covariant ReloadOnSignal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.signal != widget.signal) {
      oldWidget.signal?.removeListener(_notify);
      widget.signal?.addListener(_notify);
    }
  }

  @override
  void dispose() {
    widget.signal?.removeListener(_notify);
    super.dispose();
  }

  void _notify() => widget.onSignal();

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'view_states.dart';

// owns one load cycle for a tab: placeholder, then content or an error with retry
// the dashboard re-keys tabs when the selection changes, so loading once in initState is enough
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  // setState must get a closure that returns void, so the future is assigned in a block body
  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const LoadingPlaceholder();
        if (snap.hasError) {
          final error = snap.error;
          return ErrorRetry(
            message: error is ApiException ? error.message : "Couldn't load this view.",
            onRetry: _retry,
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}

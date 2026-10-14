import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({
    super.key
});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();

}

class _ConnectivityBannerState extends State<ConnectivityBanner> {

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _hasNetwork = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkConnectivity();

    _subscription =
        _connectivity.onConnectivityChanged.listen(
            (results) {
              if (!mounted) return;
              setState(() {
                _hasNetwork = results.any(
                      (result) =>
                  result != ConnectivityResult.none,
                );
              });
            }
        );
  }

  Future<void> _checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    if(!mounted) return;

    setState(() {
      _hasNetwork = results.any(
          (result) => result != ConnectivityResult.none
      );
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    if(_hasNetwork) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      color: Theme.of(context)
      .colorScheme
      .errorContainer,
      child: Text(
        'No network connection. '
            'Showing saved news when available.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context)
              .colorScheme
              .onErrorContainer,
        ),
      ),
    );

  }

}
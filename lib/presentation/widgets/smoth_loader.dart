import 'package:flutter/material.dart';

import 'package:silence/presentation/widgets/loading_indicator.dart';

class SmoothLoader extends StatefulWidget {
  final bool isLoading;

  const SmoothLoader({super.key, required this.isLoading});

  @override
  State<SmoothLoader> createState() => _SmoothLoaderState();
}

class _SmoothLoaderState extends State<SmoothLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _shouldShow = true;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void didUpdateWidget(covariant SmoothLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isLoading && _shouldShow) {
      _fadeController.reverse();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _shouldShow = false);
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _shouldShow
        ? FadeTransition(
            opacity: _fadeAnimation,
            child: const AppLoader(size: 60),
          )
        : const SizedBox.shrink();
  }
}

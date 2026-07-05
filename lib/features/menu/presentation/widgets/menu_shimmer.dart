import 'package:flutter/material.dart';

class MenuShimmer extends StatefulWidget {
  const MenuShimmer({super.key});

  @override
  State<MenuShimmer> createState() => _MenuShimmerState();
}

class _MenuShimmerState extends State<MenuShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          children: [
            _ShimmerBox(
              animation: _controller.value,
              height: 48,
              margin: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 5,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, _) => _ShimmerBox(
                  animation: _controller.value,
                  width: 96,
                  height: 40,
                  borderRadius: 24,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: 6,
                itemBuilder: (_, _) => _ShimmerBox(
                  animation: _controller.value,
                  borderRadius: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.animation,
    this.width,
    this.height,
    this.margin,
    this.borderRadius = 12,
  });

  final double animation;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final base = const Color(0xFFECECF0);
    final highlight = Color.lerp(base, Colors.white, animation)!;

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: highlight,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

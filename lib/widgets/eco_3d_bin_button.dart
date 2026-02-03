import 'package:flutter/material.dart';

class Eco3DBinButton extends StatefulWidget {
  final String imageUrl; // Name changed to imageUrl
  final String label;
  final Color color;
  final VoidCallback onTap;

  const Eco3DBinButton({
    super.key,
    required this.imageUrl,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<Eco3DBinButton> createState() => _Eco3DBinButtonState();
}

class _Eco3DBinButtonState extends State<Eco3DBinButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
      lowerBound: 0.0,
      upperBound: 0.05,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.85),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        Future.delayed(const Duration(milliseconds: 150), widget.onTap);
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double totalScale =
              _scale + (_scale == 1.0 ? _controller.value : 0.0);

          return Transform.scale(
            scale: totalScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 90, // Thoda adjust kiya size
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withOpacity(0.4),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(15),
                  // 🌐 CHANGED TO IMAGE.NETWORK
                  child: Image.network(
                    widget.imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          color: widget.color,
                          strokeWidth: 2,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.broken_image, color: widget.color),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ImageSelectorWidget extends StatefulWidget {
  final List<String> images;
  final double itemSize;
  final Gradient? gradient;
  final int initialSelectedIndex;
  final ValueChanged<int>? onSelect;
  final double borderRadius;
  final double borderWidth;
  final Color selectedBorderColor;
  final Color unselectedBorderColor;
  final double spacing;

  const ImageSelectorWidget({
    super.key,
    required this.images,
    this.itemSize = 120,
    this.gradient,
    this.initialSelectedIndex = 0,
    this.onSelect,
    this.borderRadius = 10,
    this.borderWidth = 2,
    this.selectedBorderColor = Colors.pinkAccent,
    this.unselectedBorderColor = Colors.white,
    this.spacing = 8,
  });

  @override
  State<ImageSelectorWidget> createState() => _ImageSelectorWidgetState();
}

class _ImageSelectorWidgetState extends State<ImageSelectorWidget> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.itemSize,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: widget.spacing),
        itemCount: widget.images.length,
        separatorBuilder: (_, _) => SizedBox(width: widget.spacing),
        itemBuilder: (context, index) {
          final image = widget.images[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
              if (widget.onSelect != null) widget.onSelect!(index);
            },
            child: Container(
              height: widget.itemSize,
              width: widget.itemSize,
              decoration: BoxDecoration(
                gradient: widget.gradient,
                image: DecorationImage(
                  image: AssetImage(image),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: Border.all(
                  color: isSelected
                      ? widget.unselectedBorderColor
                      : widget.selectedBorderColor,
                  width: widget.borderWidth,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class BoardIcon extends StatefulWidget {
  const BoardIcon({
    required this.icon,
    required this.color,
    required this.size,
    this.text,
    super.key,
  });

  final String icon;
  final String? text;
  final Color color;
  final double size;

  @override
  State<BoardIcon> createState() => _BoardIconState();
}

class _BoardIconState extends State<BoardIcon> {
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: FittedBox(
        child: Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.all(Radius.circular(6.96)),
            border: Border.all(
              width: 1,
              color: Colors.black.withOpacity(0.1),
            ),
          ),
          alignment: Alignment.center,
          child: ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
            child: SvgPicture.asset(
              widget.icon.isEmpty ? 'assets/board_icons/1.svg' : widget.icon,
              width: 15,
            ),
          ),
        ),
      ),
    );
  }
}

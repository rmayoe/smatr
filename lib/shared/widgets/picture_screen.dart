import 'package:practae/constants/assets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PictureScreen extends StatefulWidget {
  final Widget image;
  final Object heroTag;

  const PictureScreen({
    super.key,
    required this.image,
    required this.heroTag,
  });

  @override
  State<PictureScreen> createState() => _PictureScreenState();
}

class _PictureScreenState extends State<PictureScreen> {
  bool isLightBackground = true;

  double startY = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isLightBackground ? white : black,
      appBar: AppBar(
        backgroundColor: transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: GestureDetector(
        onTap: () {
          setState(() {
            isLightBackground = !isLightBackground;
          });
        },
        onVerticalDragStart: (details) {
          startY = details.globalPosition.dy;
        },
        onVerticalDragUpdate: (details) {
          final dragDistance = details.globalPosition.dy - startY;
          if (dragDistance <= -100) {
            _onBackPressed();
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: isLightBackground ? white : black,
              width: double.infinity,
              height: double.infinity,
            ),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.sizeOf(context).height / 12,
              ),
              child: Hero(
                tag: widget.heroTag,
                child: Center(
                  child: InteractiveViewer(
                    maxScale: 3.2,
                    minScale: 1.0,
                    clipBehavior: Clip.none,
                    child: widget.image,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 3, 19, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: _onBackPressed,
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (isLightBackground ? black : white)
                                .withAlpha(70),
                          ),
                          child: SvgPicture.asset(
                            AppAssets.caretLeft,
                            width: 30,
                            height: 30,
                            colorFilter: ColorFilter.mode(
                              (isLightBackground ? black : white),
                              BlendMode.srcATop,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onMenuPressed,
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (isLightBackground ? black : white)
                                .withAlpha(70),
                          ),
                          child: SvgPicture.asset(
                            AppAssets.menu,
                            width: 20,
                            height: 20,
                            colorFilter: ColorFilter.mode(
                              (isLightBackground ? black : white),
                              BlendMode.srcATop,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: GestureDetector(
                onTap: _onBackPressed,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 19),
                    child: SvgPicture.asset(
                      AppAssets.caretUp,
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        (isLightBackground ? black : white),
                        BlendMode.srcATop,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onBackPressed() {
    Navigator.of(context).pop();
  }

  void onMenuPressed() {}
}

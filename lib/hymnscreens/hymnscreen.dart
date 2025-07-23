import 'package:flutter/material.dart';

class hymnscreen extends StatefulWidget {
  final String title;
  final String lyrics;
  final Color textcolorName;

  const hymnscreen({
    super.key,
    required this.title,
    required this.lyrics,
    required this.textcolorName,
  });

  @override
  State<hymnscreen> createState() => _hymnscreenState();
}

class _hymnscreenState extends State<hymnscreen> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title,
            style: TextStyle(color: widget.textcolorName, fontSize: 15),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          flexibleSpace: Image.asset(
            'assets/173387.jpg',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.03),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06,
                      vertical: screenHeight * 0.01,
                    ),
                    child: SelectableText(
                      widget.lyrics,
                      style: TextStyle(color: widget.textcolorName),
                      textAlign: TextAlign.left,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Center(
                    child: Image.asset(
                      'assets/fsflogo.jpg',
                      height: screenHeight * 0.05,
                      width: screenWidth * 0.5,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AuthHeading extends StatelessWidget {
  final String logo;
  final double logoSize;

  const AuthHeading({
    super.key,
    required this.logo,
    required this.logoSize,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        logo,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

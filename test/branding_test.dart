import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesysmobile_2026/widgets/header_section.dart';

void main() {
  testWidgets('header renders the GenesysMeta SVG logo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HeaderSection()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

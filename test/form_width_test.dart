import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

Future<double> nameFieldWidth(WidgetTester tester, double screenWidth) async {
  tester.view.physicalSize = Size(screenWidth, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: BookingFormPage()));
  return tester
      .getSize(find.widgetWithText(TextFormField, 'Guest name'))
      .width;
}

void main() {
  testWidgets('on a tablet the form is at most 600 wide', (tester) async {
    expect(await nameFieldWidth(tester, 1600), 600);
  });

  testWidgets('on a phone the form uses the full width minus padding',
      (tester) async {
    expect(await nameFieldWidth(tester, 400), 400 - 2 * 16);
  });
}

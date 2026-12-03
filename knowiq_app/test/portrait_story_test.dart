import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/growth/presentation/success_story.dart';
import 'package:knowiq_app/features/profile/presentation/cartoon_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Photo cartoon keeps the dimensions and changes the tones', () async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const Color(0xff6d89ab), ui.BlendMode.src);
    final picture = recorder.endRecording();
    final photo = await picture.toImage(24, 32);
    final encoded = await cartoonPhoto(photo);
    final codec = await ui.instantiateImageCodec(base64Decode(encoded));
    final cartoon = (await codec.getNextFrame()).image;
    final originalPixels = await photo.toByteData();
    final cartoonPixels = await cartoon.toByteData();
    expect(cartoon.width, photo.width);
    expect(cartoon.height, photo.height);
    expect(cartoonPixels!.getUint32(0), isNot(originalPixels!.getUint32(0)));
    cartoon.dispose();
    codec.dispose();
    photo.dispose();
    picture.dispose();
  });

  testWidgets('Story preview uses the completed activity and real totals', (
    tester,
  ) async {
    const state = AppState(streakDays: 3, totalXp: 85, sessionsCompleted: 4);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSuccessStory(
                context,
                state,
                result: '4 of 5 right',
                activity: 'Working Memory',
              ),
              child: const Text('Share result'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Share result'));
    await tester.pumpAndSettle();
    expect(find.text('Working Memory'), findsOneWidget);
    expect(find.text('4 of 5 right'), findsOneWidget);
    expect(find.textContaining('85 points'), findsOneWidget);
    expect(find.textContaining('3-day streak'), findsOneWidget);
    expect(find.text('Share achievement card'), findsOneWidget);
    expect(find.text('Save image'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Your success story'), findsNothing);
  });
}

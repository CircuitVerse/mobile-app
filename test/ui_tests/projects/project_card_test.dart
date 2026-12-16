import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/projects.dart';
import 'package:mobile_app/ui/views/projects/components/project_card.dart';

import '../../setup/test_data/mock_projects.dart';
import '../../utils_tests/image_test_utils.dart';

Project projectWithImageUrl(String url) {
  final json = jsonDecode(jsonEncode(mockProject)) as Map<String, dynamic>;
  final attributes = json['data']['attributes'] as Map<String, dynamic>;
  (attributes['image_preview'] as Map<String, dynamic>)['url'] = url;
  return Project.fromJson(json);
}

Future<void> pumpProjectCard(WidgetTester tester, Project project) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectCard(project: project, onPressed: () {}),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('ProjectCardTest -', () {
    testWidgets('shows fallback image when image URL is empty', (tester) async {
      await pumpProjectCard(tester, projectWithImageUrl(''));

      expect(find.byType(FadeInImage), findsNothing);
      // The bundled default project image is a plain Image widget.
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('shows fallback image for server default image', (
      tester,
    ) async {
      await pumpProjectCard(
        tester,
        projectWithImageUrl('/assets/empty_project/default-67cdbaf7.png'),
      );

      expect(find.byType(FadeInImage), findsNothing);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('shows network image when URL is valid', (tester) async {
      await provideMockedNetworkImages(() async {
        await pumpProjectCard(tester, projectWithImageUrl('/img/default.png'));

        expect(find.byType(FadeInImage), findsOneWidget);
        // Note: FadeInImage builds an internal Image once loaded, so only
        // assert on FadeInImage itself here.
      });
    });
  });
}

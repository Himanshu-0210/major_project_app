import 'package:flutter_test/flutter_test.dart';
import 'package:major_project_app/main.dart';
import 'package:provider/provider.dart';
import 'package:major_project_app/models/classification_model.dart';

void main() {
  testWidgets('App builds without crash', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ClassificationModel(),
        child: const WasteApp(),
      ),
    );
    expect(find.text('AI Waste Classifier'), findsOneWidget);
  });
}
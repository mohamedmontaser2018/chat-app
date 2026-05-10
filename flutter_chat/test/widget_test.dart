import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_chat/main.dart';

void main() {
  testWidgets('ChatApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ChatApp());
    expect(find.byType(ChatApp), findsOneWidget);
  });
}

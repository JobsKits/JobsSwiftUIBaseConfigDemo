import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_swiftui_bridge/main.dart';

// 作用：用测试信使模拟原生调用，验证握手、预填、主题变化、回传和失败重试。
void main() {
  const channel = MethodChannel('com.jobs/native_flutter');
  const codec = StandardMethodCodec();

  testWidgets('已收到文本、编辑和回传，主题变化不重置输入', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    var accept = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'ready' || accept;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const JobsBridgePage());
    await tester.pump();
    expect(calls.single.method, 'ready');

    // 测试时直接投递 Swift 侧的 open，不要求另起模拟器。
    Future<Object?> open(Map<String, Object> arguments) async {
      ByteData? response;
      await messenger.handlePlatformMessage(
        channel.name,
        codec.encodeMethodCall(MethodCall('open', arguments)),
        (data) => response = data,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      return codec.decodeEnvelope(response!);
    }

    const message = {
      'requestId': 'test-1',
      'prefill': 'Hello, Jobs!',
      'title': 'SwiftUI ↔ Flutter',
      'replyTitle': '返回 SwiftUI',
      'failure': '回传失败',
      'dark': false,
    };
    expect(await open({'requestId': 'incomplete'}), false);
    expect(await open(message), true);
    expect(find.text('Hello, Jobs!'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '你好，SwiftUI 👋');
    expect(await open({...message, 'dark': true}), true);
    expect(find.text('你好，SwiftUI 👋'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(TextField))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('返回 SwiftUI'));
    await tester.pumpAndSettle();
    expect(find.text('回传失败'), findsOneWidget);
    expect(calls.last.method, 'result');
    expect(calls.last.arguments, {
      'requestId': 'test-1',
      'data': {'text': '你好，SwiftUI 👋'},
    });

    accept = true;
    await tester.tap(find.text('返回 SwiftUI'));
    await tester.pumpAndSettle();
    expect(calls.map((call) => call.method), ['ready', 'result', 'result']);
    expect(find.text('回传失败'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}

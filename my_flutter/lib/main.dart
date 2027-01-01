// dart format off
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
// dart format on

// 作用：接收 SwiftUI 的文本，允许编辑并将同一次请求的结果回传给宿主。
// 从工程根运行 ruby my_flutter/prepare.rb，再在 SwiftUI 靶场打开 Flutter 双向通信。
void main() {
  runApp(const JobsBridgePage());
}

class JobsBridgePage extends StatefulWidget {
  const JobsBridgePage({super.key});

  @override
  State<JobsBridgePage> createState() => _JobsBridgePageState();
}

class _JobsBridgePageState extends State<JobsBridgePage> {
  static const channel = MethodChannel('com.jobs/native_flutter');
  final _editor = TextEditingController();
  String? _requestId;
  String _title = 'Flutter';
  String _replyTitle = 'SwiftUI';
  String _failure = 'SwiftUI ↔ Flutter';
  bool _dark = false;
  bool _sending = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // 先注册监听，再通知 SwiftUI 可以调用 open，避免丢失首条消息。
    channel.setMethodCallHandler(_handleCall);
    unawaited(_connect());
  }

  Future<void> _connect() async {
    try {
      final accepted = await channel
          .invokeMethod<bool>('ready')
          .timeout(const Duration(seconds: 8));
      if (accepted != true && mounted) {
        setState(() => _failed = true);
      }
    } on Exception {
      if (mounted) {
        setState(() => _failed = true);
      }
    }
  }

  Future<bool> _handleCall(MethodCall call) async {
    if (call.method != 'open') {
      throw MissingPluginException(call.method);
    }
    final args = call.arguments;
    if (!mounted ||
        args is! Map ||
        args['requestId'] is! String ||
        args['prefill'] is! String ||
        args['title'] is! String ||
        args['replyTitle'] is! String ||
        args['failure'] is! String) {
      return false;
    }
    setState(() {
      // 同一次请求重新同步外观时，保留正在编辑的文字和光标。
      if (_requestId != args['requestId']) {
        _requestId = args['requestId'] as String;
        _editor.text = args['prefill'] as String;
      }
      _title = args['title'] as String;
      _replyTitle = args['replyTitle'] as String;
      _failure = args['failure'] as String;
      _dark = args['dark'] == true;
      _failed = false;
    });
    return true;
  }

  Future<void> _reply() async {
    if (_sending || _requestId == null) {
      return;
    }
    setState(() => _sending = true);
    var accepted = false;
    try {
      accepted =
          await channel
              .invokeMethod<bool>('result', {
                'requestId': _requestId,
                'data': {
                  'text': _editor.text,
                },
              })
              .timeout(const Duration(seconds: 8)) ==
          true;
    } on Exception {
      accepted = false;
    }
    // 页面可能已被宿主收走。失败时仍留在原地，用户可以重试或取消。
    if (mounted) {
      setState(() {
        _sending = accepted;
        _failed = !accepted;
      });
    }
  }

  @override
  void dispose() {
    channel.setMethodCallHandler(null);
    _editor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Builder(builder: _form),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FlutterLogo(size: 48),
        const SizedBox(height: 16),
        Text(
          _title,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        if (_requestId != null) ...[
          TextField(
            controller: _editor,
            decoration: const InputDecoration(
              labelText: 'Flutter → SwiftUI',
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _reply(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _sending ? null : _reply,
            child: Text(_replyTitle),
          ),
        ] else if (!_failed)
          const Center(child: CircularProgressIndicator()),
        if (_failed)
          Text(
            _failure,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}

@TestOn('linux || mac-os')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:slide_book/internals/ai/models/ai_attachment.dart';
import 'package:slide_book/internals/ai/models/ai_cancellation.dart';
import 'package:slide_book/internals/ai/models/ai_message.dart';
import 'package:slide_book/internals/ai/providers/claude_code_provider.dart';

/// Writes a fake `claude` executable running [body] (a shell script).
Future<String> _fakeClaude(Directory dir, String body) async {
  final file = File('${dir.path}/claude');
  await file.writeAsString('#!/bin/sh\n$body\n');
  await Process.run('chmod', ['+x', file.path]);
  return file.path;
}

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('fake_claude_'));
  tearDown(() => dir.delete(recursive: true));

  test('passes attachments as readable files and cleans them up', () async {
    // Echoes its arguments back and records the attachment's contents.
    final exe = await _fakeClaude(dir, r'''
for last; do :; done
path=$(printf '%s\n' "$last" | grep '^- ' | head -n 1 | cut -c3-)
cat "$path" > "$(dirname "$0")/seen"
printf '{"is_error": false, "result": "%s"}' "$*" | tr '\n' ' '
''');
    final provider = ClaudeCodeProvider(executable: exe);

    final reply = await provider.sendMessage(
      [
        AiMessage.user(
          'Explain it',
          attachments: [
            AiAttachment(
              name: 'notes.pdf',
              mimeType: 'application/pdf',
              bytes: Uint8List.fromList(utf8.encode('PDFDATA')),
            ),
          ],
        ),
      ],
      systemPrompt: 'Be a lecturer',
    );

    expect(reply, contains('--tools Read'));
    expect(reply, contains('--add-dir'));
    expect(reply, contains('Be a lecturer'));
    expect(await File('${dir.path}/seen').readAsString(), 'PDFDATA');
    final tempDirs = Directory.systemTemp
        .listSync()
        .where((e) => e.path.contains('slide_book_ai_'));
    expect(tempDirs, isEmpty, reason: 'attachments are deleted afterwards');
  });

  test('without attachments no tools are enabled', () async {
    final exe = await _fakeClaude(
      dir,
      r'''printf '{"is_error": false, "result": "%s"}' "$*" | tr '\n' ' ' ''',
    );
    final reply = await ClaudeCodeProvider(executable: exe)
        .sendMessage([const AiMessage.user('hi')]);
    expect(reply, contains('--tools  '));
    expect(reply, isNot(contains('--add-dir')));
  });

  test('cancelling kills the process', () async {
    final exe = await _fakeClaude(dir, 'sleep 30');
    final cancellation = AiCancellation();
    final started = DateTime.now();
    final reply = ClaudeCodeProvider(executable: exe).sendMessage(
      [const AiMessage.user('hi')],
      cancellation: cancellation,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    cancellation.cancel();

    await expectLater(reply, throwsA(isA<AiCancelledException>()));
    expect(DateTime.now().difference(started), lessThan(const Duration(seconds: 5)));
  });
}

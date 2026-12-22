/// Reading List: a small invented app with two pages.
///
/// It keeps book titles on the device and lets you tick them off.
/// Copy this file into the `dsl/` folder of a new-app workspace, then check it.
/// This does not change anything on FlutterFlow:
///
///   flutterflow ai validate dsl/reading_list.dart
library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';

void buildReadingList(App app) {
  final book = app.struct('Book', {'title': string, 'finished': bool_});
  app.state('books', listOf(book), persisted: true);

  app.page(
    'BooksPage',
    route: '/',
    isInitial: true,
    body: Scaffold(
      appBar: AppBar(title: 'Reading list'),
      body: Container(
        padding: 16,
        child: Column(
          spacing: 12,
          children: [
            Expanded(
              ListView(
                source: AppState('books'),
                spacing: 8,
                itemBuilder: (item) => Row(
                  spacing: 8,
                  crossAxis: CrossAxis.center,
                  children: [
                    Checkbox(
                      value: item['finished'],
                      onChanged: [
                        UpdateAppState.updateItemAtIndex(
                          'books',
                          item.index,
                          Struct(book, {
                            'title': item['title'],
                            'finished': Not(item['finished']),
                          }),
                        ),
                      ],
                    ),
                    Expanded(Text(item['title'], style: Styles.bodyLarge)),
                  ],
                ),
              ),
            ),
            Button(
              'Add a book',
              name: 'AddBookButton',
              width: double.infinity,
              onTap: Navigate('AddBookPage'),
            ),
          ],
        ),
      ),
    ),
  );

  app.page(
    'AddBookPage',
    route: '/add-book',
    body: Scaffold(
      appBar: AppBar(title: 'Add a book'),
      body: Container(
        padding: 16,
        child: Column(
          spacing: 12,
          children: [
            TextField(name: 'titleInput', hint: 'Book title'),
            Button(
              'Save',
              name: 'SaveBookButton',
              width: double.infinity,
              onTap: [
                If(
                  Not(Equals(WidgetState('titleInput', WidgetStateProperty.text), '')),
                  then: [
                    UpdateAppState.addToList(
                      'books',
                      Struct(book, {
                        'title': WidgetState('titleInput', WidgetStateProperty.text),
                        'finished': false,
                      }),
                    ),
                    ClearTextField('titleInput'),
                    NavigateBack(),
                  ],
                  orElse: Snackbar('Enter a title first.'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> main(List<String> args) async {
  String? value(String flag) {
    final i = args.indexOf(flag);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  const known = {'--project-id', '--project-name', '--commit-message', '--dry-run'};
  final unknown = args.where((a) => a.startsWith('--') && !known.contains(a));
  if (unknown.isNotEmpty) {
    stderr.writeln('Unknown option: ${unknown.join(', ')}');
    exit(64);
  }

  try {
    await flutterFlowAI(
      buildReadingList,
      projectId: value('--project-id'),
      projectName: value('--project-name'),
      commitMessage: value('--commit-message'),
      dryRun: args.contains('--dry-run'),
    );
  } catch (error, stackTrace) {
    stderr.writeln(formatFlutterFlowAIError(error, stackTrace: stackTrace));
    exit(1);
  }
}

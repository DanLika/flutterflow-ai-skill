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
                    // Two icons, not a Checkbox. A Checkbox keeps its own tick
                    // and can show the wrong one after the second tap.
                    IconButton(
                      'check_box',
                      visible: item['finished'],
                      onTap: UpdateAppState.updateItemAtIndex(
                        'books',
                        item.index,
                        Struct(book, {'title': item['title'], 'finished': false}),
                      ),
                    ),
                    IconButton(
                      'check_box_outline_blank',
                      visible: Not(item['finished']),
                      onTap: UpdateAppState.updateItemAtIndex(
                        'books',
                        item.index,
                        Struct(book, {'title': item['title'], 'finished': true}),
                      ),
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
              height: 48,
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
            // The form shows its own message under the field when it is empty.
            Form(
              name: 'BookForm',
              child: TextField(name: 'titleInput', label: 'Book title', required: true),
            ),
            Button(
              'Save',
              name: 'SaveBookButton',
              width: double.infinity,
              height: 48,
              onTap: [
                ValidateForm('BookForm'),
                UpdateAppState.addToList(
                  'books',
                  Struct(book, {
                    'title': WidgetState('titleInput', WidgetStateProperty.text),
                    'finished': false,
                  }),
                ),
                ClearTextField('titleInput'),
                NavigateBack(navigateToRootPageOnFailure: true),
              ],
            ),
            // The arrow in the app bar is hard to see in light mode.
            Button(
              'Back',
              name: 'BackButton',
              width: double.infinity,
              height: 48,
              onTap: NavigateBack(navigateToRootPageOnFailure: true),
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

  // Stops at every word it does not know. Without this, a mistyped --dry-run
  // would be ignored and the script would push.
  const withValue = {'--project-id', '--project-name', '--commit-message'};
  for (var i = 0; i < args.length; i++) {
    if (withValue.contains(args[i])) {
      i++;
    } else if (args[i] != '--dry-run') {
      stderr.writeln('Unknown option: ${args[i]}');
      exit(64);
    }
  }

  // A workspace that has this file already belongs to a project, and the script
  // could change that project. This check does not catch every such workspace,
  // so the dry run must also say "Resolved target mode: create".
  if (value('--project-id') == null &&
      File('lib/flutterflow_project.dart').existsSync()) {
    stderr.writeln('This workspace already belongs to a project. '
        'Make a new workspace for a new app.');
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

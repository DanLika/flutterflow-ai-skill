/// One change to the existing Reading List app: an About page and a button
/// that opens it.
///
/// Copy this file into the `dsl/` folder of the workspace that is linked to the
/// app. If your workspace is not called `reading_list`, change the import below
/// to the `name:` in its `pubspec.yaml`. This checks it and pushes nothing:
///
///   flutterflow ai run dsl/edit_reading_list.dart --project-id <project-id> --dry-run
///
/// Push it once. Running an insert script again can add the button twice.
library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:reading_list/flutterflow_project.dart' as ff;

void addAboutPage(App app) {
  // Does nothing if the page is already there.
  app.ensurePage(
    'AboutPage',
    route: '/about',
    body: Scaffold(
      appBar: AppBar(title: 'About'),
      body: Container(
        padding: 16,
        child: Column(
          spacing: 12,
          children: [
            Text('A small app for my books.', style: Styles.bodyLarge),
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

  // Stops the script if there is no such widget, or more than one.
  final addButton = ff.Pages.booksPage.widgets.byText('Add a book').single;

  // The two buttons sit in a Column here. In a Row, this width makes the whole
  // row disappear. See "Move existing widgets" in pages-and-components.md.
  app.editPage(ff.Pages.booksPage, (page) {
    page.ensureInsertedAfter(
      addButton,
      Button(
        'About',
        name: 'AboutButton',
        width: double.infinity,
        height: 48,
        onTap: Navigate('AboutPage'),
      ),
    );
  });
}

Future<void> main(List<String> args) async {
  String? value(String flag) {
    final i = args.indexOf(flag);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  // Stops at every word it does not know. Without this, a mistyped --dry-run
  // would be ignored and the script would push.
  const withValue = {'--project-id', '--commit-message'};
  for (var i = 0; i < args.length; i++) {
    if (withValue.contains(args[i])) {
      i++;
    } else if (args[i] != '--dry-run') {
      stderr.writeln('Unknown option: ${args[i]}');
      exit(64);
    }
  }

  if (value('--project-id') == null) {
    stderr.writeln('Pass --project-id, so the change goes to the right project.');
    exit(64);
  }

  try {
    await flutterFlowAI(
      addAboutPage,
      projectId: value('--project-id'),
      commitMessage: value('--commit-message'),
      dryRun: args.contains('--dry-run'),
    );
  } catch (error, stackTrace) {
    stderr.writeln(formatFlutterFlowAIError(error, stackTrace: stackTrace));
    exit(1);
  }
}

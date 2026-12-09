import 'package:flutter/material.dart';

import '../common/translation/app_translations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(final BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.translate('home.greeting'),
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            context.translate('app.title'),
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

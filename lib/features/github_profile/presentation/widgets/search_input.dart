import 'package:flutter/material.dart';

class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    required this.onSearch,
    this.enabled = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final bool enabled;

  void _submit() {
    final username = controller.text.trim();
    if (username.isEmpty) return;
    onSearch(username);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final canSearch = enabled && value.text.trim().isNotEmpty;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.username],
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'GitHub username',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 52,
              child: Tooltip(
                message: 'Search GitHub username',
                child: FilledButton(
                  onPressed: canSearch ? _submit : null,
                  child: const Text('Search'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

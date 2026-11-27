import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/ui/failure_message.dart';
import 'item_form_view.dart';
import 'item_form_view_model.dart';

class ItemFormPage extends ConsumerWidget {
  const ItemFormPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(itemFormViewModelProvider);
    final failure = state.failure;
    return ItemFormView(
      submitting: state.submitting,
      error: failure == null ? null : failureMessage(failure),
      titleError: failure is ValidationFailure ? failure.fields['title'] : null,
      onSubmit: (title) async {
        final saved = await ref.read(itemFormViewModelProvider.notifier).submit(title);
        if (!saved || !context.mounted) return;
        showFeedback(context, 'Item criado');
        context.pop();
      },
    );
  }
}

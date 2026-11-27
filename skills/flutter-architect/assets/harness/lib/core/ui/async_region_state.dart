import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_harness/kit/kit.dart';

import 'failure_message.dart';

/// Ponte entre o estado do Riverpod e a região assíncrona da `flutter-layout`.
///
/// `hasValue` vem primeiro: durante um refresh o conteúdo continua na tela.
/// Isso só é seguro porque filtro e id são chave de `family`; um provider que
/// recarregasse por `ref.watch` do filtro mostraria os dados do filtro antigo.
extension AsyncRegionState<T> on AsyncValue<T> {
  RegionState<T> toRegion() {
    if (hasValue) return RegionData(requireValue);
    if (hasError && !isLoading) return RegionError(failureMessage(error!));
    return const RegionLoading();
  }
}

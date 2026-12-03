import 'package:flutter/widgets.dart';

/// Rebuilds every mounted element, including routes whose page widget is
/// cached by the navigator.
///
/// [AppColor] and `AppStrings` are static facades: changing the theme or the
/// locale does not dirty the widgets that read them, so the normal inherited
/// propagation cannot reach them. This is the same deep rebuild GetX performed
/// for its `forceAppUpdate` and disappears once both facades move to inherited
/// lookups.
void reassembleUi() {
  final WidgetsBinding binding = WidgetsBinding.instance;
  final Element? root = binding.rootElement;
  final BuildOwner? owner = binding.buildOwner;
  if (root != null && owner != null) {
    owner.reassemble(root);
  }
}

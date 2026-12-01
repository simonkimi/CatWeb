import 'dart:async';

import 'package:catweb/utils/widget.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class CupertinoSwitchField extends StatelessWidget {
  const CupertinoSwitchField({super.key, required this.value, this.onChanged});

  final ValueNotifier<bool> value;
  final FutureOr<bool> Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    return value.obx((current) {
      return GlassSwitch(
        value: current,
        onChanged: (next) {
          final callback = onChanged;
          if (callback == null) {
            value.value = next;
            return;
          }
          unawaited(() async {
            value.value = await callback(next);
          }());
        },
      );
    });
  }
}

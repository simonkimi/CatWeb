import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class RuleScannerPage extends HookWidget {
  const RuleScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final handled = useRef(false);

    void onDetect(BarcodeCapture capture) {
      if (handled.value || !context.mounted) return;
      String? raw;
      for (final barcode in capture.barcodes) {
        final value = barcode.rawValue?.trim();
        if (value != null && value.isNotEmpty) {
          raw = value;
          break;
        }
      }
      if (raw == null) return;
      handled.value = true;
      Navigator.of(context).pop(raw);
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('扫描规则'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Icon(CupertinoIcons.back),
        ),
      ),
      child: MobileScanner(onDetect: onDetect),
    );
  }
}

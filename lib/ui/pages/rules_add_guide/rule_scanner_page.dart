import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class RuleScannerPage extends StatefulWidget {
  const RuleScannerPage({super.key});

  @override
  State<RuleScannerPage> createState() => _RuleScannerPageState();
}

class _RuleScannerPageState extends State<RuleScannerPage> {
  var _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled || !mounted) return;
    String? raw;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        raw = value;
        break;
      }
    }
    if (raw == null) return;
    _handled = true;
    Navigator.of(context).pop(raw);
  }

  @override
  Widget build(BuildContext context) {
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
      child: MobileScanner(onDetect: _onDetect),
    );
  }
}

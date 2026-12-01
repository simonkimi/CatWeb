import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';
import 'package:catweb/data/translation/site_translation_service.dart';

/// Reads the binding for every parse so open pages also see imports/removals.
final class SiteTranslationParser implements ParserEngine {
  const SiteTranslationParser({
    required this.uuid,
    required this.translations,
    required this.parser,
  });

  final String uuid;
  final SiteTranslationService translations;
  final RustParserEngine parser;

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) {
    cancellation.throwIfCancelled();
    return translations.withDictionary(uuid, (dictionary) {
      cancellation.throwIfCancelled();
      return RustParserEngine(
        dictionary: dictionary,
        listParser: parser.listParser,
        galleryParser: parser.galleryParser,
        readerParser: parser.readerParser,
      ).parse(job, cancellation);
    });
  }
}

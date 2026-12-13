import 'package:catweb/data/dictionary/site_dictionary_service.dart';
import 'package:catweb/data/loading/cancellation.dart';
import 'package:catweb/data/site_runtime/runtime_contracts.dart';
import 'package:catweb/data/site_runtime/rust_parser_engine.dart';

/// Reads the binding for every parse so open pages also see imports/removals.
final class SiteDictionaryParser implements ParserEngine {
  const SiteDictionaryParser({
    required this.uuid,
    required this.dictionaries,
    required this.parser,
  });

  final String uuid;
  final SiteDictionaryService dictionaries;
  final RustParserEngine parser;

  @override
  Future<ParsedPayload<T>> parse<T>(
    ParseJob<T> job,
    CancellationScope cancellation,
  ) {
    cancellation.throwIfCancelled();
    return dictionaries.withDictionary(uuid, (dictionary) {
      cancellation.throwIfCancelled();
      return RustParserEngine(
        dictionary: dictionary,
        listParser: parser.listParser,
        galleryParser: parser.galleryParser,
        readerParser: parser.readerParser,
        autoCompleteParser: parser.autoCompleteParser,
        pageScript: parser.pageScript,
        processorPageScript: parser.processorPageScript,
      ).parse(job, cancellation);
    });
  }

  @override
  Future<ParsedPayload<T>> runPage<T>(
    PageScriptJob<T> job,
    CancellationScope cancellation,
  ) {
    cancellation.throwIfCancelled();
    return dictionaries.withDictionary(uuid, (dictionary) {
      cancellation.throwIfCancelled();
      return RustParserEngine(
        dictionary: dictionary,
        listParser: parser.listParser,
        galleryParser: parser.galleryParser,
        readerParser: parser.readerParser,
        autoCompleteParser: parser.autoCompleteParser,
        pageScript: parser.pageScript,
        processorPageScript: parser.processorPageScript,
      ).runPage(job, cancellation);
    });
  }
}

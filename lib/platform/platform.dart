/// Browser features. The stub keeps tests running outside a browser.
library;

export 'platform_stub.dart' if (dart.library.js_interop) 'platform_web.dart';

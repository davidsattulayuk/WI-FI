import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target);

bool openUrlInBrowser(String url) {
  _windowOpen(url, '_blank');
  return true;
}


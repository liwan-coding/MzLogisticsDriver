import 'dart:html' as html;

/// Drop cache-bust / stray query params so the address bar stays hash-only,
/// e.g. `http://127.0.0.1:8080/#/trips` instead of `...?v=delitruck2#/trips`.
void cleanWebUrl() {
  final location = html.window.location;
  final search = location.search;
  if (search == null || search.isEmpty || search == '?') {
    return;
  }
  final clean = '${location.origin}${location.pathname}${location.hash}';
  html.window.history.replaceState(null, '', clean);
}

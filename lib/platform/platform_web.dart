import 'dart:js_interop';

// Implemented in web/housefull.js.
@JS('housefull.isInstalled')
external bool _isInstalled();
@JS('housefull.canInstall')
external bool _canInstall();
@JS('housefull.isIos')
external bool _isIos();
@JS('housefull.isInAppBrowser')
external bool _isInAppBrowser();
@JS('housefull.isIosSafari')
external bool _isIosSafari();
@JS('housefull.isMuted')
external bool _isMuted();
@JS('housefull.install')
external JSPromise<JSAny?> _install();
@JS('housefull.share')
external JSPromise<JSBoolean> _share(String text, String url);
@JS('housefull.playSound')
external void _playSound(String name, int delay);
@JS('housefull.setMuted')
external void _setMuted(bool value);
@JS('housefull.setPath')
external void _setPath(String path);
@JS('housefull.onKeyboard')
external void _onKeyboard(JSFunction changed);

bool get isInstalled => _isInstalled();
bool get canInstall => _canInstall();
bool get isIos => _isIos();
bool get isInAppBrowser => _isInAppBrowser();

/// Safari itself, not Chrome or another browser on an iPhone.
bool get isIosSafari => _isIosSafari();
bool get isMuted => _isMuted();
Future<void> install() async => _install().toDart;

/// Opens the phone's share menu. False when the browser has none.
Future<bool> share(String text, String url) async =>
    (await _share(text, url).toDart).toDart;

/// Plays a sound, [delay] milliseconds from now.
void playSound(String name, [int delay = 0]) => _playSound(name, delay);
void setMuted(bool value) => _setMuted(value);
void setPath(String path) => _setPath(path);

/// Calls [changed] with the height the keyboard covers, 0 once it closes.
void onKeyboard(void Function(double height) changed) =>
    _onKeyboard(((JSNumber height) => changed(height.toDartDouble)).toJS);

@JS('housefull.call')
external void _call(int number, String line, String telugu);
@JS('housefull.hush')
external void _hush();
@JS('housefull.isCallerMuted')
external bool _isCallerMuted();
@JS('housefull.setCallerMuted')
external void _setCallerMuted(bool value);
@JS('housefull.remember')
external void _remember(String key, String value);
@JS('housefull.recall')
external String _recall(String key);

/// Says a number and its funny line aloud.
void call(int number, String line, String telugu) =>
    _call(number, line, telugu);
void hush() => _hush();
bool get isCallerMuted => _isCallerMuted();
void setCallerMuted(bool value) => _setCallerMuted(value);

/// Small notes kept on this device.
void remember(String key, String value) => _remember(key, value);
String recall(String key) => _recall(key);

@JS('housefull.keepAwake')
external void _keepAwake(bool value);

/// Keeps the screen on, because listening players rarely touch it.
void keepAwake(bool value) => _keepAwake(value);

bool get isInstalled => false;
bool get canInstall => false;
bool get isIos => false;
bool get isInAppBrowser => false;
bool get isIosSafari => false;
bool get isMuted => false;
Future<void> install() async {}
Future<bool> share(String text, String url) async => false;
void playSound(String name, [int delay = 0]) {}
void setMuted(bool value) {}
void setPath(String path) {}
void onKeyboard(void Function(double height) changed) {}
void call(int number, String line, String telugu) {}
void hush() {}
bool get isCallerMuted => false;
void setCallerMuted(bool value) {}
final _notes = <String, String>{};
void remember(String key, String value) => _notes[key] = value;
String recall(String key) => _notes[key] ?? '';
void keepAwake(bool value) {}

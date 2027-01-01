import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF2A0A10);
const curtain = Color(0xFF9B1630);
const curtainDark = Color(0xFF4A0716);

/// The painted board: nearly black, so bulbs and letters glow.
const board = Color(0xFF1D0509);
const bulb = Color(0xFFFFD34E);
const cream = Color(0xFFFFF6DC);
const soft = Color(0xFFF0CFC6);
const teal = Color(0xFF0B7A75);
const win = Color(0xFF1B8A4B);
const stampInk = Color(0xFF3A2BB0);

/// Old cinema ticket paper: balcony, first class and nela.
const papers = [Color(0xFFFFE08A), Color(0xFFFFC2D1), Color(0xFFBDE8C6)];
const classes = ['BALCONY', 'FIRST CLASS', 'NELA TICKET'];

/// Ball colours, one for each group of ten.
const _balls = [
  Color(0xFFE23D3D),
  Color(0xFFEF7B1A),
  Color(0xFF1B8A4B),
  Color(0xFF2176D2),
  Color(0xFFC2337F),
  Color(0xFF0B7A75),
  Color(0xFF6B45C6),
  Color(0xFFB0530A),
  Color(0xFF34507A),
];
Color ballColor(int number) => _balls[(number ~/ 10).clamp(0, 8)];

Color darker(Color c, [double by = 0.35]) => Color.lerp(c, Colors.black, by)!;
Color lighter(Color c, [double by = 0.35]) => Color.lerp(c, Colors.white, by)!;

/// Signboard letters: the name, numbers and big moments.
TextStyle sign(double size, {Color color = cream}) =>
    TextStyle(fontFamily: 'Bungee', fontSize: size, height: 1.1, color: color);

/// Titles, names and buttons. Baloo Tammudu, a Telugu type family.
TextStyle display(double size, {Color color = cream}) => TextStyle(
  fontFamily: 'Baloo',
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w700,
  color: color,
);

/// Reading text.
TextStyle reading(double size, {Color color = soft}) => TextStyle(
  fontFamily: 'Baloo',
  fontSize: size,
  height: 1.3,
  fontWeight: FontWeight.w500,
  color: color,
);

final houseTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: bulb,
    brightness: Brightness.dark,
    primary: bulb,
    onPrimary: ink,
    surface: curtainDark,
  ),
  scaffoldBackgroundColor: curtainDark,
  dialogTheme: DialogThemeData(
    backgroundColor: board,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: bulb, width: 2),
    ),
    titleTextStyle: display(23),
    contentTextStyle: reading(16),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: cream,
    contentTextStyle: reading(16, color: ink),
    behavior: SnackBarBehavior.floating,
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: bulb,
      minimumSize: const Size(48, 48),
      textStyle: display(16),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: curtainDark,
    errorStyle: reading(14, color: const Color(0xFFFFC9C2)),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: bulb, width: 2.5),
    ),
  ),
);

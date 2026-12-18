import 'package:flutter/material.dart';

const pine = Color(0xff123f37),
    green = Color(0xff096653),
    ink = Color(0xff152e29),
    muted = Color(0xff50645f),
    paper = Color(0xfff5f7f4),
    line = Color(0xffdce5df),
    mint = Color(0xffdef3e8),
    amber = Color(0xff814600),
    sand = Color(0xffffefcf),
    red = Color(0xff9d2c22),
    rose = Color(0xffffe9e4);
final theme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: paper,
  colorScheme: ColorScheme.fromSeed(
    seedColor: green,
    primary: green,
    surface: Colors.white,
    error: red,
    onSurface: ink,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: paper,
    foregroundColor: ink,
    elevation: 0,
    centerTitle: false,
    surfaceTintColor: Colors.transparent,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 54),
      backgroundColor: green,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.all(16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xffaebeb6)),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: pine,
    behavior: SnackBarBehavior.floating,
  ),
);
const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink);
const small = TextStyle(fontSize: 14, height: 1.35, color: muted);

class Notice extends StatelessWidget {
  const Notice(
    this.message, {
    super.key,
    this.retry,
    this.action = 'Try again',
    this.warning = true,
  });
  final String message, action;
  final VoidCallback? retry;
  final bool warning;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: warning ? sand : mint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: small.copyWith(color: warning ? amber : pine),
            ),
          ),
          if (retry != null) TextButton(onPressed: retry, child: Text(action)),
        ],
      ),
    ),
  );
}

void tell(BuildContext c, String message) {
  ScaffoldMessenger.of(c)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class WidthLimit extends StatelessWidget {
  const WidthLimit(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: child,
    ),
  );
}

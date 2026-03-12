import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../presentation/widgets/custom_text_field_decoration.dart';
import '../resources/dimension_resources.dart';

class AppTheme {

  static ThemeData appThemeData = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.grey.shade100,
    textTheme: GoogleFonts.sofiaSansExtraCondensedTextTheme(),
    // textTheme: GoogleFonts.arimoTextTheme(),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      iconSize: 30,
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: const Color(0xfff8F9FA),
      hintStyle: GoogleFonts.sofiaSansExtraCondensed(
          color: Colors.grey,
          fontWeight: FontWeight.w300,
      ),
      iconColor: Colors.deepPurple.shade600,
      prefixIconColor: Colors.deepPurple.shade600,
      filled: true,
      floatingLabelBehavior: FloatingLabelBehavior.auto,

      enabledBorder: GradientUnderlineInputBorder(
        borderSide: BorderSide.none,
        gradient: LinearGradient(
          colors: [Colors.purple, Colors.deepPurple.shade600],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      elevation: 2.2,
      showUnselectedLabels: false,
      showSelectedLabels: true,
      unselectedIconTheme: IconThemeData(color: Colors.grey),
      selectedIconTheme: IconThemeData(color: Colors.deepPurple.shade600),
      selectedLabelStyle: TextStyle(color: Colors.deepPurple.shade600),

    ),
    appBarTheme: AppBarTheme(
      iconTheme: IconThemeData(
        color: Colors.white
      ),
      color: Colors.deepPurple.shade600,
      titleTextStyle: GoogleFonts.sofiaSansExtraCondensed(
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontSize: Dim.D_25

      ),
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(15),
        ),
      ),
    ),


    cardTheme: CardTheme(
      elevation: 5.0,
      color: Colors.deepPurple.shade300,
    ),


  );

}
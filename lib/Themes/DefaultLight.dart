import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const primary = Color.fromRGBO(244, 244, 244, 1);
const onPrimary = Color.fromRGBO(255, 255, 255, 1);
const secondary = Color.fromRGBO(40, 75, 99, 1);
const onSecondary = Color.fromRGBO(42, 157, 143, 1);

ThemeData get defaultLight => ThemeData(
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        background: primary,
      ),
      cardColor: primary,
      scaffoldBackgroundColor: secondary,
//-------------------------------------------------------------------------
//AppBar Theme Data
//-------------------------------------------------------------------------
      appBarTheme: const AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.dark, // <-- iOS
          statusBarIconBrightness: Brightness.dark, // <-- Android
        ),
        elevation: 1.0,
        backgroundColor: primary,
        foregroundColor: secondary,
        iconTheme: IconThemeData(
          color: secondary,
        ),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
          color: secondary,
        ),
      ),

//-------------------------------------------------------------------------
// Bottom Navigation Bar Theme Data
//-------------------------------------------------------------------------
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: primary,
        unselectedItemColor: secondary,
        selectedItemColor: onSecondary,
        selectedIconTheme: IconThemeData(color: onSecondary),
        unselectedIconTheme: IconThemeData(color: secondary),
        selectedLabelStyle: TextStyle(color: onSecondary),
        unselectedLabelStyle: TextStyle(color: secondary),
      ),

//------------------------------------------------------------------------------
// Elevated Button Theme Data
//------------------------------------------------------------------------------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          // TODO: figure out dynamic sizing
          shape: MaterialStateProperty.all(
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(10.0),
              ),
            ),
          ),
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 8.0,
          )),
          textStyle: MaterialStateProperty.resolveWith<TextStyle?>((states) {
            return TextStyle(
              fontSize: 18.0,
              fontFamily: 'Montserrat',
            );
          }),
          foregroundColor: MaterialStateProperty.all(primary), // <-- Text Color
          backgroundColor:
              MaterialStateProperty.all(onSecondary), // <-- Button color
          overlayColor: MaterialStateProperty.resolveWith<Color?>((states) {
            if (states.contains(MaterialState.pressed)) {
              return secondary; // <-- Splash color
            }
            return null;
          }),
        ),
      ),
//------------------------------------------------------------------------------
// Text Button Theme Data
//------------------------------------------------------------------------------
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: MaterialStateProperty.all(
            Colors.transparent,
          ),
          alignment: Alignment.center,
          textStyle: MaterialStateProperty.resolveWith<TextStyle?>((states) {
            return TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 16.0,
                height: 2.0,
                color: onPrimary);
          }),
        ),
      ),
//-------------------------------------------------------------------------
// Text Fields
//-------------------------------------------------------------------------
      textSelectionTheme: const TextSelectionThemeData(
          cursorColor: onSecondary,
          selectionColor: onSecondary,
          selectionHandleColor: onSecondary),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.all(16.0),
        filled: true,
        iconColor: const Color.fromRGBO(250, 250, 250, 1),
        prefixIconColor: const Color.fromRGBO(250, 250, 250, 1),
        suffixIconColor: const Color.fromRGBO(250, 250, 250, 1),
        labelStyle: const TextStyle(
          fontFamily: 'Montserrat',
          color: Color.fromRGBO(42, 157, 143, 1),
          fontSize: 18,
        ),
        hintStyle: TextStyle(
          fontFamily: 'Montserrat',
          color: const Color.fromRGBO(250, 250, 250, 1).withOpacity(0.3),
        ),
        border: const OutlineInputBorder(
          borderSide: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 1),
          ),
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.shade500,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(
            width: 1.5,
            color: Color.fromRGBO(42, 157, 143, 1),
          ),
          borderRadius: BorderRadius.all(
            Radius.circular(10.0),
          ),
        ),
      ),

//-------------------------------------------------------------------------
//Text Theme Data
//-------------------------------------------------------------------------
      textTheme: const TextTheme(
        //Initial Page Headers
        displayLarge: TextStyle(
          fontSize: 60,
          color: primary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
          height: 1.5,
        ),

        // Card User Name
        displayMedium: TextStyle(
          fontSize: 32,
          color: primary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        // Subtitles
        displaySmall: TextStyle(
          fontSize: 16,
          color: primary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        headlineMedium: TextStyle(
          fontSize: 21,
          color: primary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          color: onPrimary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        // Initial Page Text
        titleMedium: TextStyle(
          fontSize: 18,
          color: primary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        titleSmall: TextStyle(
          fontSize: 18,
          color: onSecondary,
          fontFamily: 'Montserrat',
        ),

        //Buttons
        labelLarge: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: primary,
          fontFamily: 'Montserrat',
        ),

        // Divider
        labelSmall: TextStyle(
          fontSize: 16.0,
          color: onSecondary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        // Message Screen: used for the text messages
        bodyLarge: TextStyle(
          fontSize: 18.0,
          color: secondary,
          fontWeight: FontWeight.bold,
          fontFamily: 'Montserrat',
        ),

        //UserCard Textfield Information
        bodyMedium: TextStyle(
          fontSize: 16.0,
          color: secondary,
          fontFamily: 'Montserrat',
        ),
      ),
    );

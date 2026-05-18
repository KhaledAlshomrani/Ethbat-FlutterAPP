// Import Flutter material package for UI components and themes
import "package:flutter/material.dart";

// Import Google Fonts package to use custom fonts
import "package:google_fonts/google_fonts.dart";

// AppTheme class contains all application theme settings
class AppTheme {

  // Main dark navy brand color
  static const Color brandNavy = Color(0xFF123D78);

  // Secondary blue brand color
  static const Color brandBlue = Color(0xFF185EA0);

  // Accent teal color
  static const Color brandTeal = Color(0xFF12AFC0);

  // Main background color of the app
  static const Color background = Color(0xFFF1F7FC);

  // Default card and surface color
  static const Color surface = Colors.white;

  // Soft surface color used for inputs/backgrounds
  static const Color surfaceSoft = Color(0xFFE8F2FB);

  // Main text color
  static const Color text = Color(0xFF102B4E);

  // Muted/light text color
  static const Color muted = Color(0xFF5D7694);

  // Function that builds and returns the app theme
  static ThemeData build(bool isArabic) {

    // Creates a color scheme using the brand colors
    final scheme = ColorScheme.fromSeed(
      seedColor: brandNavy,
      brightness: Brightness.light,
      primary: brandNavy,
      secondary: brandTeal,
      tertiary: brandBlue,
      surface: surface,
    );

    // Base theme configuration
    final base = ThemeData(
      useMaterial3: true, // Enables Material 3 design
      colorScheme: scheme,
      scaffoldBackgroundColor: background, // App background color
      cardColor: surface, // Default card color
    );

    // Custom text theme using Google Fonts
    final textTheme = GoogleFonts.notoSansTextTheme(base.textTheme).copyWith(

      // Large headlines style
      headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: text,
      ),

      // Medium headlines style
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: text,
      ),

      // Large titles style
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: text,
      ),

      // Main body text style
      bodyLarge: GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: text,
      ),

      // Medium body text style
      bodyMedium: GoogleFonts.notoSans(
        fontSize: 14,
        height: 1.4,
        color: text,
      ),

      // Small body text style
      bodySmall: GoogleFonts.notoSans(
        fontSize: 12,
        color: muted,
      ),
    );

    // Returns the final customized theme
    return base.copyWith(

      // Apply custom text theme
      textTheme: textTheme,

      // AppBar styling
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // Transparent app bar
        elevation: 0, // Removes shadow
        scrolledUnderElevation: 0,
      ),

      // Card widget styling
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // Rounded corners
        ),
      ),

      // Chip widget styling
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,

        // Selected chip background color with transparency
        selectedColor: brandTeal.withValues(alpha: 0.16),

        backgroundColor: Colors.white,

        // Chip text style
        labelStyle: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: brandNavy,
        ),
      ),

      // Input fields styling
      inputDecorationTheme: InputDecorationTheme(
        filled: true,

        // Background color for text fields
        fillColor: surfaceSoft,

        // Hint text style
        hintStyle: textTheme.bodyMedium?.copyWith(color: muted),

        // Padding inside input fields
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),

        // Default border style
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),

        // Enabled state border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),

        // Focused state border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(
            color: brandTeal,
            width: 1.5,
          ),
        ),
      ),

      // Elevated button styling
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(

          // Removes shadow
          elevation: 0,

          // Button background color
          backgroundColor: brandNavy,

          // Text/icon color
          foregroundColor: Colors.white,

          // Internal padding
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),

          // Button text style
          textStyle: textTheme.bodyLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),

          // Rounded corners
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      // Outlined button styling
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(

          // Text color
          foregroundColor: brandNavy,

          // Border styling
          side: BorderSide(
            color: brandBlue.withValues(alpha: 0.22),
          ),

          // Padding
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),

          // Text style
          textStyle: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),

          // Rounded corners
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      // Bottom navigation bar styling
      bottomNavigationBarTheme: BottomNavigationBarThemeData(

        // Removes shadow
        elevation: 0,

        // Navigation bar background
        backgroundColor: surface,

        // Selected item color
        selectedItemColor: brandNavy,

        // Unselected item color
        unselectedItemColor: muted,

        // Keeps all labels/icons visible
        type: BottomNavigationBarType.fixed,

        // Selected label style
        selectedLabelStyle: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),

        // Unselected label style
        unselectedLabelStyle: textTheme.bodySmall,
      ),
    );
  }
}

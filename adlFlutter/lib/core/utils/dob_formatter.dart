/// Utility class for formatting Date of Birth (DOB) strings
class DobFormatter {
  /// Handles multiple input formats:
  /// - ISO 8601: "2003-07-26T18:30:00.000Z"
  /// - Simple date: "2003-07-26"
  /// Output format: "May 15, 1999" or "15 May 1999" based on locale
  
  /// Formats a DOB string to a readable date format
  /// 
  /// [dob] - Date string in ISO 8601 format (e.g., "2003-07-26T18:30:00.000Z") 
  ///         or simple format (e.g., "2003-07-26")
  /// Returns formatted string like "July 26, 2003" or "Add birthday" if invalid/null
  static String formatDob(String? dob) {
    if (dob == null || dob.isEmpty) {
      return 'Add birthday';
    }

    try {
      // Try to parse as ISO 8601 or any standard DateTime format
      final date = DateTime.parse(dob);
      
      // Format: "July 26, 2003"
      return _formatDate(date);
    } catch (e) {
      // If parsing fails, try manual parsing for "YYYY-MM-DD" format
      try {
        final dateParts = dob.split('-');
        if (dateParts.length >= 3) {
          final year = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final day = int.parse(dateParts[2].split('T').first); // Handle "26T18:30:00.000Z"
          
          final date = DateTime(year, month, day);
          return _formatDate(date);
        }
      } catch (_) {
        // If all parsing fails, return the original string
      }
      return dob;
    }
  }

  /// Formats a DateTime to a readable string
  /// Format: "Month Day, Year" (e.g., "May 15, 1999")
  static String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthName = months[date.month - 1];
    return '$monthName ${date.day}, ${date.year}';
  }

  /// Alternative format: "DD MMM YYYY" (e.g., "15 May 1999")
  static String formatDobShort(String? dob) {
    if (dob == null || dob.isEmpty) {
      return 'Add birthday';
    }

    try {
      // Try to parse as ISO 8601 or any standard DateTime format
      final date = DateTime.parse(dob);
      
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final monthName = months[date.month - 1];
      return '${date.day} $monthName ${date.year}';
    } catch (e) {
      // If parsing fails, try manual parsing
      try {
        final dateParts = dob.split('-');
        if (dateParts.length >= 3) {
          final year = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final day = int.parse(dateParts[2].split('T').first);
          
          const months = [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];

          final monthName = months[month - 1];
          return '$day $monthName $year';
        }
      } catch (_) {
        // If all parsing fails, return original
      }
      return dob;
    }
  }

  /// Parses DOB string to DateTime
  /// Handles ISO 8601 format and simple date format
  /// Returns null if parsing fails
  static DateTime? parseDob(String? dob) {
    if (dob == null || dob.isEmpty) {
      return null;
    }

    try {
      // Try to parse as ISO 8601 or any standard DateTime format
      return DateTime.parse(dob);
    } catch (e) {
      // If parsing fails, try manual parsing for "YYYY-MM-DD" format
      try {
        final dateParts = dob.split('-');
        if (dateParts.length >= 3) {
          final year = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final day = int.parse(dateParts[2].split('T').first);
          
          return DateTime(year, month, day);
        }
      } catch (_) {
        // If all parsing fails, return null
      }
      return null;
    }
  }
}


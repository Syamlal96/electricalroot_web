class FinancialYearHelper {
  // Financial Year runs from April 1 to March 31
  
  /// Get current financial year string (e.g., "FY 2024-25")
  static String getCurrentFY() {
    final now = DateTime.now();
    final year = now.month >= 4 ? now.year : now.year - 1;
    return 'FY ${year.toString().substring(2)}-${(year + 1).toString().substring(2)}';
  }
  
  /// Get FY string for a given date
  static String getFYForDate(DateTime date) {
    final year = date.month >= 4 ? date.year : date.year - 1;
    return 'FY ${year.toString().substring(2)}-${(year + 1).toString().substring(2)}';
  }
  
  /// Get start date of a financial year (e.g., "FY 24-25" -> April 1, 2024)
  static DateTime getFYStartDate(String fy) {
    // Extract year from "FY 24-25" format
    final yearStr = fy.split(' ')[1].split('-')[0];
    final year = 2000 + int.parse(yearStr);
    return DateTime(year, 4, 1); // April 1
  }
  
  /// Get end date of a financial year (e.g., "FY 24-25" -> March 31, 2025)
  static DateTime getFYEndDate(String fy) {
    final yearStr = fy.split(' ')[1].split('-')[0];
    final year = 2000 + int.parse(yearStr);
    return DateTime(year + 1, 3, 31, 23, 59, 59); // March 31
  }
  
  /// Get list of all FYs from 2019 to current
  static List<String> getAllFYs() {
    final currentFY = getCurrentFY();
    final currentYear = int.parse(currentFY.split(' ')[1].split('-')[0]);
    final startYear = 19; // FY 2019-20
    
    final fys = <String>[];
    for (int year = startYear; year <= currentYear; year++) {
      fys.add('FY $year-${(year + 1).toString().padLeft(2, '0')}');
    }
    
    return fys.reversed.toList(); // Most recent first
  }
  
  /// Check if a date falls within a financial year
  static bool isDateInFY(DateTime date, String fy) {
    final start = getFYStartDate(fy);
    final end = getFYEndDate(fy);
    return date.isAfter(start.subtract(const Duration(days: 1))) && 
           date.isBefore(end.add(const Duration(days: 1)));
  }
  
  /// Get full FY display name (e.g., "FY 2024-25")
  static String getFYDisplayName(String fy) {
    final parts = fy.split(' ')[1].split('-');
    final year1 = 2000 + int.parse(parts[0]);
    final year2 = 2000 + int.parse(parts[1]);
    return 'FY $year1-$year2';
  }
}

import 'package:shared_preferences/shared_preferences.dart';
import '../models/salary.dart';

class SharedPrefsUtils {
  static const String _keySettings = 'salary_settings';
  static const String _keyTotalEarned = 'total_earned';
  static const String _keyLastUpdated = 'last_updated';
  static const String _keyInitialSetup = 'initial_setup';

  static Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  // 保存设置
  static Future<void> saveSettings(SalarySettings settings) async {
    final prefs = await _prefs;
    prefs.setString(_keySettings, settings.toJson().toString());
  }

  // 加载设置
  static Future<SalarySettings> loadSettings() async {
    final prefs = await _prefs;
    final settingsString = prefs.getString(_keySettings);
    
    if (settingsString != null) {
      // 解析保存的设置
      try {
        final settingsMap = _parseSettingsString(settingsString);
        return SalarySettings.fromJson(settingsMap);
      } catch (e) {
        return SalarySettings();
      }
    }
    
    return SalarySettings();
  }

  static Map<String, dynamic> _parseSettingsString(String str) {
    // 手动解析保存的JSON字符串
    final Map<String, dynamic> result = {};
    
    // 提取monthlySalary
    final salaryMatch = RegExp(r'"monthlySalary":\s*([\d.]+)').firstMatch(str);
    if (salaryMatch != null) {
      result['monthlySalary'] = double.parse(salaryMatch.group(1)!);
    }
    
    // 提取payday
    final paydayMatch = RegExp(r'"payday":\s*(\d+)').firstMatch(str);
    if (paydayMatch != null) {
      result['payday'] = int.parse(paydayMatch.group(1)!);
    }
    
    // 提取workDays
    final workDaysMatch = RegExp(r'"workDays":\s*\[(.*?)\]').firstMatch(str);
    if (workDaysMatch != null) {
      final daysStr = workDaysMatch.group(1)!;
      result['workDays'] = daysStr.split(',').map((e) => int.parse(e.trim())).toList();
    }
    
    // 提取includeWeekends
    final weekendMatch = RegExp(r'"includeWeekends":\s*(true|false)').firstMatch(str);
    if (weekendMatch != null) {
      result['includeWeekends'] = weekendMatch.group(1) == 'true';
    }
    
    return result;
  }

  // 保存总工资
  static Future<void> saveTotalEarned(double amount) async {
    final prefs = await _prefs;
    prefs.setDouble(_keyTotalEarned, amount);
    prefs.setString(_keyLastUpdated, DateTime.now().toIso8601String());
  }

  // 加载总工资
  static Future<SalaryData> loadSalaryData() async {
    final prefs = await _prefs;
    final totalEarned = prefs.getDouble(_keyTotalEarned) ?? 0;
    final lastUpdatedStr = prefs.getString(_keyLastUpdated);
    
    DateTime lastUpdated;
    try {
      lastUpdated = lastUpdatedStr != null ? DateTime.parse(lastUpdatedStr) : DateTime.now();
    } catch (e) {
      lastUpdated = DateTime.now();
    }
    
    return SalaryData(totalEarned: totalEarned, lastUpdated: lastUpdated);
  }

  // 检查是否首次安装
  static Future<bool> isFirstInstall() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyInitialSetup) ?? true;
  }

  // 设置首次安装标记
  static Future<void> setFirstInstallComplete() async {
    final prefs = await _prefs;
    prefs.setBool(_keyInitialSetup, false);
  }
}

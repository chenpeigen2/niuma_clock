import 'package:flutter/material.dart';
import '../models/salary.dart';
import '../utils/date_utils.dart' as date_utils;
import '../utils/shared_prefs.dart';

class SalaryProvider with ChangeNotifier {
  SalarySettings _settings = SalarySettings();
  SalaryData _salaryData = SalaryData(lastUpdated: DateTime.now());
  
  bool _isLoading = true;

  // Getters
  SalarySettings get settings => _settings;
  SalaryData get salaryData => _salaryData;
  bool get isLoading => _isLoading;

  // 计算今日工资
  double get todaySalary {
    return _settings.dailySalary;
  }

  // 计算本月已得工资
  double get thisMonthEarned {
    final today = DateTime.now();
    
    // 判断今天是否在当前发薪周期内
    final cycleStart = date_utils.SalaryDateUtils.getCurrentCycleStart(_settings.payday);
    final cycleEnd = date_utils.SalaryDateUtils.getCurrentCycleEnd(_settings.payday);
    
    if (today.isAfter(cycleEnd)) {
      // 已经超过发薪日，全额工资
      return _settings.monthlySalary;
    }
    
    if (today.isBefore(cycleStart)) {
      // 还没到周期开始，还在上一个周期
      return 0;
    }
    
    // 计算已工作天数
    int workDays = date_utils.SalaryDateUtils.calculateWorkDays(
      cycleStart,
      today,
      _settings.workDays,
      _settings.includeWeekends,
    );
    
    return workDays * _settings.dailySalary;
  }

  // 获取当前发薪周期
  DateTime get currentCycleStart => date_utils.SalaryDateUtils.getCurrentCycleStart(_settings.payday);
  DateTime get currentCycleEnd => date_utils.SalaryDateUtils.getCurrentCycleEnd(_settings.payday);

  // 获取本月总工作天数
  int get thisMonthWorkDays {
    final cycleStart = date_utils.SalaryDateUtils.getCurrentCycleStart(_settings.payday);
    final cycleEnd = date_utils.SalaryDateUtils.getCurrentCycleEnd(_settings.payday);
    
    return date_utils.SalaryDateUtils.calculateWorkDays(
      cycleStart,
      cycleEnd,
      _settings.workDays,
      _settings.includeWeekends,
    );
  }

  // 初始化
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await SharedPrefsUtils.loadSettings();
      _salaryData = await SharedPrefsUtils.loadSalaryData();
    } catch (e) {
      debugPrint('初始化失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // 更新设置
  Future<void> updateSettings(SalarySettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    await SharedPrefsUtils.saveSettings(_settings);
  }

  // 更新月薪
  Future<void> updateMonthlySalary(double salary) async {
    final newSettings = _settings.copyWith(monthlySalary: salary);
    await updateSettings(newSettings);
  }

  // 更新发薪日
  Future<void> updatePayday(int payday) async {
    final newSettings = _settings.copyWith(payday: payday);
    await updateSettings(newSettings);
  }

  // 更新是否计算周末
  Future<void> updateIncludeWeekends(bool include) async {
    final newSettings = _settings.copyWith(includeWeekends: include);
    await updateSettings(newSettings);
  }

  // 更新工作日
  Future<void> updateWorkDays(Set<int> workDays) async {
    final newSettings = _settings.copyWith(workDays: workDays);
    await updateSettings(newSettings);
  }

  // 增加总工资（模拟发薪）
  Future<void> addTotalEarned(double amount) async {
    _salaryData = _salaryData.copyWith(
      totalEarned: _salaryData.totalEarned + amount,
      lastUpdated: DateTime.now(),
    );
    notifyListeners();
    await SharedPrefsUtils.saveTotalEarned(_salaryData.totalEarned);
  }

  // 重置总工资
  Future<void> resetTotalEarned() async {
    _salaryData = SalaryData(totalEarned: 0, lastUpdated: DateTime.now());
    notifyListeners();
    await SharedPrefsUtils.saveTotalEarned(0);
  }
}

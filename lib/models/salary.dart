import 'package:flutter/foundation.dart';

class SalarySettings {
  double monthlySalary; // 月薪
  int payday; // 发薪日（几号）
  Set<int> workDays; // 工作日（1=周一，7=周日）
  bool includeWeekends; // 是否计算周末

  SalarySettings({
    this.monthlySalary = 8000,
    this.payday = 10,
    this.workDays = const {1, 2, 3, 4, 5},
    this.includeWeekends = false,
  });

  // 获取日薪（按22天计算）
  double get dailySalary {
    return monthlySalary / 22;
  }

  // 获取小时薪（按10小时/天，22天计算）
  double get hourlySalary {
    return monthlySalary / 22 / 10;
  }

  Map<String, dynamic> toJson() {
    return {
      'monthlySalary': monthlySalary,
      'payday': payday,
      'workDays': workDays.toList(),
      'includeWeekends': includeWeekends,
    };
  }

  factory SalarySettings.fromJson(Map<String, dynamic> json) {
    return SalarySettings(
      monthlySalary: (json['monthlySalary'] as num?)?.toDouble() ?? 8000,
      payday: json['payday'] as int? ?? 10,
      workDays: Set<int>.from(json['workDays'] ?? [1, 2, 3, 4, 5]),
      includeWeekends: json['includeWeekends'] as bool? ?? false,
    );
  }

  SalarySettings copyWith({
    double? monthlySalary,
    int? payday,
    Set<int>? workDays,
    bool? includeWeekends,
  }) {
    return SalarySettings(
      monthlySalary: monthlySalary ?? this.monthlySalary,
      payday: payday ?? this.payday,
      workDays: workDays ?? this.workDays,
      includeWeekends: includeWeekends ?? this.includeWeekends,
    );
  }
}

class SalaryData {
  double totalEarned; // 总共赚到的钱
  DateTime lastUpdated; // 最后更新时间

  SalaryData({
    this.totalEarned = 0,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalEarned': totalEarned,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory SalaryData.fromJson(Map<String, dynamic> json) {
    return SalaryData(
      totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  SalaryData copyWith({
    double? totalEarned,
    DateTime? lastUpdated,
  }) {
    return SalaryData(
      totalEarned: totalEarned ?? this.totalEarned,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

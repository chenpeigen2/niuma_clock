import 'package:flutter/material.dart';

class SalaryDateUtils {
  // 获取当前周期的开始日期（上一个发薪日的后一天）
  static DateTime getCurrentCycleStart(int payday) {
    final now = DateTime.now();
    int currentMonthPayday = payday;
    
    if (now.day < payday) {
      // 还没到这个月的发薪日，周期从上个月开始
      currentMonthPayday = payday;
    }
    
    final thisMonthPayday = DateTime(now.year, now.month, currentMonthPayday);
    
    if (now.isBefore(thisMonthPayday)) {
      // 还没到发薪日，周期从上个月发薪日的后一天开始
      final lastMonth = DateTime(now.year, now.month - 1, currentMonthPayday);
      return lastMonth.add(const Duration(days: 1));
    } else {
      // 已经过了发薪日，周期从这个月发薪日的后一天开始
      return thisMonthPayday.add(const Duration(days: 1));
    }
  }

  // 获取当前周期的结束日期（今天或下一个发薪日）
  static DateTime getCurrentCycleEnd(int payday) {
    final now = DateTime.now();
    int currentMonthPayday = payday;
    
    if (now.day < payday) {
      // 还没到这个月的发薪日，周期到这个月发薪日为止
      currentMonthPayday = payday;
    }
    
    return DateTime(now.year, now.month, currentMonthPayday);
  }

  // 计算从startDate到endDate的工作天数
  static int calculateWorkDays(
    DateTime startDate,
    DateTime endDate,
    Set<int> workDays,
    bool includeWeekends,
  ) {
    int workDaysCount = 0;
    DateTime currentDate = startDate;
    
    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      int weekday = currentDate.weekday; // 1=周一，7=周日
      
      if (includeWeekends) {
        // 如果计算周末，所有天数都算
        workDaysCount++;
      } else {
        // 只算工作日
        if (workDays.contains(weekday)) {
          workDaysCount++;
        }
      }
      
      currentDate = currentDate.add(const Duration(days: 1));
    }
    
    return workDaysCount;
  }

  // 格式化金额
  static String formatCurrency(double amount) {
    return '¥${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}';
  }

  // 格式化日期
  static String formatDate(DateTime date) {
    return '${date.year}年${date.month}月${date.day}日';
  }

  // 获取两个日期之间的天数
  static int daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }
}

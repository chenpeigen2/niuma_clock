import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/salary_provider.dart';
import '../widgets/salary_card.dart';
import '../utils/date_utils.dart' as date_utils;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SalaryProvider>();
    final settings = provider.settings;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '牛马时钟',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            
            // 顶部统计卡片
            _buildTopStats(context, provider),
            
            const SizedBox(height: 24),
            
            // 本月统计
            _buildSectionTitle('本月统计'),
            const SizedBox(height: 12),
            
            // 本月工资卡片
            SalaryCard(
              title: '本月已得工资',
              value: date_utils.SalaryDateUtils.formatCurrency(provider.thisMonthEarned),
              subtitle: '周期: ${date_utils.SalaryDateUtils.formatDate(provider.currentCycleStart)} - ${date_utils.SalaryDateUtils.formatDate(provider.currentCycleEnd)}',
              icon: Icons.account_balance_wallet,
              valueColor: Colors.green,
            ),
            
            const SizedBox(height: 24),
            
            // 工资明细
            _buildSectionTitle('工资明细'),
            const SizedBox(height: 12),
            
            // 日薪卡片
            SalaryCard(
              title: '日薪',
              value: date_utils.SalaryDateUtils.formatCurrency(settings.dailySalary),
              subtitle: '按22天计算',
              icon: Icons.today,
              valueColor: Colors.blue,
            ),
            
            const SizedBox(height: 16),
            
            // 今日和总工资卡片
            Row(
              children: [
                Expanded(
                  child: SalaryCard(
                    title: '今日工资',
                    value: date_utils.SalaryDateUtils.formatCurrency(provider.todaySalary),
                    icon: Icons.access_time,
                    valueColor: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SalaryCard(
                    title: '总工资',
                    value: date_utils.SalaryDateUtils.formatCurrency(provider.salaryData.totalEarned),
                    icon: Icons.savings,
                    valueColor: Colors.purple,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 发薪日信息
            _buildPaydayInfo(context, settings.payday),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTopStats(BuildContext context, SalaryProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667eea).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.trending_up, color: Colors.white70, size: 24),
                  SizedBox(width: 8),
                  Text(
                    '本月进度',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date_utils.SalaryDateUtils.formatCurrency(provider.thisMonthEarned),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '已赚取',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        date_utils.SalaryDateUtils.formatCurrency(provider.settings.monthlySalary),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '月薪目标',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // 进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (provider.thisMonthEarned / provider.settings.monthlySalary).clamp(0, 1),
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${((provider.thisMonthEarned / provider.settings.monthlySalary) * 100).clamp(0, 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildPaydayInfo(BuildContext context, int payday) {
    final now = DateTime.now();
    final currentMonthPayday = DateTime(now.year, now.month, payday);
    
    int daysUntilPayday;
    if (now.isBefore(currentMonthPayday)) {
      daysUntilPayday = currentMonthPayday.difference(now).inDays;
    } else {
      // 已经过了这个月的发薪日，计算到下个月
      final nextMonthPayday = DateTime(now.year, now.month + 1, payday);
      daysUntilPayday = nextMonthPayday.difference(now).inDays;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '发薪日: 每月$payday日',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    daysUntilPayday == 0 ? '今天发薪日！' : '距离发薪还有 $daysUntilPayday 天',
                    style: TextStyle(
                      fontSize: 14,
                      color: daysUntilPayday == 0 ? Colors.green : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/salary_provider.dart';
import '../utils/date_utils.dart' as date_utils;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
          '设置',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('💰 工资设置'),
              const SizedBox(height: 12),
              _buildSalaryCard(context, provider),
              
              const SizedBox(height: 32),
              
              _buildSectionTitle('📅 发薪日设置'),
              const SizedBox(height: 12),
              _buildPaydayCard(context, provider),
              
              const SizedBox(height: 32),
              
              _buildSectionTitle('📆 工作日设置'),
              const SizedBox(height: 12),
              _buildWorkDaysCard(context, provider),
              
              const SizedBox(height: 32),
              
              _buildSectionTitle('🔧 其他设置'),
              const SizedBox(height: 12),
              _buildOtherSettingsCard(context, provider),
              
              const SizedBox(height: 32),
              
              // 统计信息
              _buildStatisticsCard(context, provider),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSalaryCard(BuildContext context, SalaryProvider provider) {
    return _buildSettingsCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '月薪',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                date_utils.SalaryDateUtils.formatCurrency(provider.settings.monthlySalary),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Slider(
            value: provider.settings.monthlySalary,
            min: 3000,
            max: 50000,
            divisions: 94, // (50000-3000)/500 = 94
            activeColor: Colors.blue,
            inactiveColor: Colors.blue.withOpacity(0.3),
            onChanged: (value) {
              provider.updateMonthlySalary(value.roundToDouble());
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '¥3,000',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              Text(
                '¥50,000',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('日薪', date_utils.SalaryDateUtils.formatCurrency(provider.settings.dailySalary)),
              _buildInfoItem('小时薪', date_utils.SalaryDateUtils.formatCurrency(provider.settings.hourlySalary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaydayCard(BuildContext context, SalaryProvider provider) {
    return _buildSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '发薪日',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '每月${provider.settings.payday}日',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Slider(
            value: provider.settings.payday.toDouble(),
            min: 1,
            max: 28,
            divisions: 27,
            activeColor: Colors.blue,
            inactiveColor: Colors.blue.withOpacity(0.3),
            onChanged: (value) {
              provider.updatePayday(value.round());
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1日',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              Text(
                '28日',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkDaysCard(BuildContext context, SalaryProvider provider) {
    final weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    final weekdayValues = [1, 2, 3, 4, 5, 6, 7];

    return _buildSettingsCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '计算周末',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Switch(
                value: provider.settings.includeWeekends,
                activeColor: Colors.blue,
                activeTrackColor: Colors.blue.withOpacity(0.3),
                onChanged: (value) {
                  provider.updateIncludeWeekends(value);
                },
              ),
            ],
          ),
          if (!provider.settings.includeWeekends) ...[
            const SizedBox(height: 16),
            const Text(
              '选择工作日',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (index) {
                final isSelected = provider.settings.workDays.contains(weekdayValues[index]);
                return FilterChip(
                  label: Text(weekdays[index]),
                  selected: isSelected,
                  selectedColor: Colors.blue.withOpacity(0.2),
                  checkmarkColor: Colors.blue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.blue : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    final newWorkDays = Set<int>.from(provider.settings.workDays);
                    if (selected) {
                      newWorkDays.add(weekdayValues[index]);
                    } else {
                      newWorkDays.remove(weekdayValues[index]);
                    }
                    if (newWorkDays.isNotEmpty) {
                      provider.updateWorkDays(newWorkDays);
                    }
                  },
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOtherSettingsCard(BuildContext context, SalaryProvider provider) {
    return _buildSettingsCard(
      child: Column(
        children: [
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('重置总工资'),
                  content: const Text('确定要将总工资重置为0吗？此操作不可恢复。'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () {
                        provider.resetTotalEarned();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('已重置总工资')),
                        );
                      },
                      child: const Text(
                        '确定',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: const [
                  Icon(Icons.restart_alt, color: Colors.red),
                  SizedBox(width: 12),
                  Text(
                    '重置总工资',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context, SalaryProvider provider) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.analytics, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text(
                  '本月统计',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem('已工作', '${provider.thisMonthWorkDays}天'),
                _buildStatItem('应工作', '22天'),
                _buildStatItem(
                  '完成率',
                  '${(provider.thisMonthWorkDays / 22 * 100).clamp(0, 100).toStringAsFixed(0)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}

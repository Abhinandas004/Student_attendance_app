import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/attendance_provider.dart';
import 'student_monthly_report_screen.dart';

class ReportsScreen extends StatefulWidget {
  final int? assignedClass;

  const ReportsScreen({super.key, this.assignedClass});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime selectedMonth = DateTime.now();
  String _sortOption = 'Alphabetical';

  Future<void> _pickMonth() async {
    final DateTime? picked = await showMonthPicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDate: selectedMonth,
    );
    if (picked != null) {
      setState(() {
        selectedMonth = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = Provider.of<StudentProvider>(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);

    // Filter students by assigned class
    final filteredStudents = widget.assignedClass != null
        ? studentProvider.students.where((s) => s.standard == widget.assignedClass).toList()
        : studentProvider.students;

    // Calculate stats for each student
    List<Map<String, dynamic>> reportData = filteredStudents.map((student) {
      final stats = attendanceProvider.getStudentStats(student.id, selectedMonth.month, selectedMonth.year);
      return {
        'student': student,
        'present': stats['present'] ?? 0,
        'absent': stats['absent'] ?? 0,
        'percentage': stats['percentage'] ?? 0.0,
      };
    }).toList();

    // Sorting
    if (_sortOption == 'Highest') {
      reportData.sort((a, b) => (b['percentage'] as num).compareTo(a['percentage'] as num));
    } else if (_sortOption == 'Lowest') {
      reportData.sort((a, b) => (a['percentage'] as num).compareTo(b['percentage'] as num));
    } else {
      reportData.sort((a, b) => (a['student'] as Student).name.compareTo((b['student'] as Student).name));
    }

    final totalPresent = reportData.fold<int>(0, (sum, data) => sum + (data['present'] as int));
    final totalAbsent = reportData.fold<int>(0, (sum, data) => sum + (data['absent'] as int));
    final totalWorkingDays = totalPresent + totalAbsent;
    final overallAverage = totalWorkingDays > 0 ? (totalPresent / totalWorkingDays) * 100 : 0.0;
    final daysInMonth = DateUtils.getDaysInMonth(selectedMonth.year, selectedMonth.month);
    int workingDaysCount = 0;
    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(selectedMonth.year, selectedMonth.month, i);
      if (date.weekday != DateTime.sunday) {
        workingDaysCount++;
      }
    }

    final lowAttendanceCount = reportData.where((data) => (data['percentage'] as double) < 75.0).length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(top: 20, bottom: 30, left: 24, right: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Attendance Report', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('Monthly attendance summary', style: GoogleFonts.inter(fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert_rounded),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (context) => Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 12),
                                    Container(width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(context).colorScheme.outline, borderRadius: BorderRadius.circular(2))),
                                    ListTile(
                                      leading: const Icon(Icons.sort_by_alpha),
                                      title: const Text('Alphabetical'),
                                      trailing: _sortOption == 'Alphabetical' ? const Icon(Icons.check, color: Color(0xFF4F46E5)) : null,
                                      onTap: () { setState(() => _sortOption = 'Alphabetical'); Navigator.pop(context); },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.arrow_upward_rounded),
                                      title: const Text('Highest Attendance'),
                                      trailing: _sortOption == 'Highest' ? const Icon(Icons.check, color: Color(0xFF4F46E5)) : null,
                                      onTap: () { setState(() => _sortOption = 'Highest'); Navigator.pop(context); },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.arrow_downward_rounded),
                                      title: const Text('Lowest Attendance'),
                                      trailing: _sortOption == 'Lowest' ? const Icon(Icons.check, color: Color(0xFF4F46E5)) : null,
                                      onTap: () { setState(() => _sortOption = 'Lowest'); Navigator.pop(context); },
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: _pickMonth,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Selected Month', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                                const SizedBox(height: 4),
                                Text(DateFormat("MMMM yyyy").format(selectedMonth), style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.calendar_today_outlined, color: Theme.of(context).colorScheme.onPrimary, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Main Stats Grid
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1)),
                            child: Column(
                              children: [
                                Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF4F46E5).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.people_outline, color: Color(0xFF4F46E5), size: 20)),
                                const SizedBox(height: 12),
                                Text(studentProvider.students.length.toString(), style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('Total Students', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1)),
                            child: Column(
                              children: [
                                Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.event_available_outlined, color: Color(0xFF10B981), size: 20)),
                                const SizedBox(height: 12),
                                Text(workingDaysCount.toString(), style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('Working Days', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1)),
                            child: Column(
                              children: [
                                Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFEF4444).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.warning_amber_outlined, color: Color(0xFFEF4444), size: 20)),
                                const SizedBox(height: 12),
                                Text(lowAttendanceCount.toString(), style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('Low Attendance', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1)),
                            child: Column(
                              children: [
                                Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFF59E0B).withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.trending_up_outlined, color: Color(0xFFF59E0B), size: 20)),
                                const SizedBox(height: 12),
                                Text('${overallAverage.toStringAsFixed(1)}%', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('Overall Average', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Student List Part
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Student Performance', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text('${studentProvider.students.length} students', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (reportData.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 50), child: Text('No students found')))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                  itemCount: reportData.length,
                  itemBuilder: (context, index) {
                    final data = reportData[index];
                    final Student student = data['student'];
                    final double percentage = data['percentage'];
                    final Color percentageColor = percentage >= 75 ? const Color(0xFF10B981) : percentage >= 50 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => StudentMonthlyReportScreen(student: student, initialMonth: selectedMonth)));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Theme.of(context).colorScheme.outline, width: 1),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40, height: 40, margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(color: const Color(0xFF4F46E5).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                  child: Center(child: Text(student.name[0].toUpperCase(), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF4F46E5)))),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(student.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
                                      Text('ID: ${student.id} • Std ${student.standard}', style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: percentageColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: percentageColor.withOpacity(0.3), width: 1)),
                                  child: Text('${percentage.toStringAsFixed(1)}%', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: percentageColor)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Present', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                                  Text(data['present'].toString(), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF10B981))),
                                ]),
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Absent', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                                  Text(data['absent'].toString(), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFEF4444))),
                                ]),
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Status', style: GoogleFonts.inter(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                                  Text(percentage >= 75 ? 'Good' : 'Low', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: percentageColor)),
                                ]),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

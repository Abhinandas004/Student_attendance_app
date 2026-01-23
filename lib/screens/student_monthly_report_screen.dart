import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/student.dart';
import '../providers/attendance_provider.dart';
import 'edit_student_screen.dart';

class StudentMonthlyReportScreen extends StatefulWidget {
  final Student student;
  final DateTime initialMonth;

  const StudentMonthlyReportScreen({
    super.key,
    required this.student,
    required this.initialMonth,
  });

  @override
  State<StudentMonthlyReportScreen> createState() => _StudentMonthlyReportScreenState();
}

class _StudentMonthlyReportScreenState extends State<StudentMonthlyReportScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.initialMonth;
  }

  void _changeMonth(int offset) {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + offset);
    });
  }

  Future<void> _makeCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: widget.student.parentPhone,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    
    final stats = attendanceProvider.getStudentStats(
      widget.student.id,
      _currentMonth.month,
      _currentMonth.year,
    );
    final percentage = stats['percentage'] ?? 0.0;
    final presentCount = stats['present'] ?? 0;
    final absentCount = stats['absent'] ?? 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.student.name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.onSurface)),
            Text('Detailed Monthly Attendance', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.normal)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary),
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (context) => EditStudentScreen(student: widget.student)));
            },
            tooltip: 'Edit Student',
          ),
          IconButton(
            icon: Icon(Icons.call_outlined, color: Theme.of(context).colorScheme.primary),
            onPressed: _makeCall,
            tooltip: 'Call Parent',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Summary Card
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Present
                    Column(children: [
                      Text(presentCount.toString(), style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF10B981))),
                      const SizedBox(height: 4),
                      Text('Present', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                    ]),
                    const VerticalDivider(color: Color(0xFFE5E7EB), thickness: 1, indent: 8, endIndent: 8),
                    // Absent
                    Column(children: [
                      Text(absentCount.toString(), style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFFEF4444))),
                      const SizedBox(height: 4),
                      Text('Absent', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                    ]),
                    const VerticalDivider(color: Color(0xFFE5E7EB), thickness: 1, indent: 8, endIndent: 8),
                    // Rate
                    Column(children: [
                      Text('${percentage.toStringAsFixed(1)}%', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF4F46E5))),
                      const SizedBox(height: 4),
                      Text('Rate', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                    ]),
                  ],
                ),
              ),
            ),

            // Calendar Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  // Month Navigator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)),
                        child: IconButton(icon: Icon(Icons.chevron_left, color: Theme.of(context).colorScheme.onSurface, size: 20), onPressed: () => _changeMonth(-1)),
                      ),
                      Text(DateFormat('MMMM yyyy').format(_currentMonth), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                      Container(
                        decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(12)),
                        child: IconButton(icon: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface, size: 20), onPressed: () => _changeMonth(1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Days Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day) => Expanded(child: Center(child: Text(day, style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600, fontSize: 12))))).toList(),
                  ),
                  const SizedBox(height: 16),
                  
                  // Calendar Grid (Inlined)
                  Builder(
                    builder: (context) {
                      final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
                      final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
                      final weekDayOffset = firstDayOfMonth.weekday % 7;
                      final List<Widget> dayWidgets = [];
                      for (int i = 0; i < weekDayOffset; i++) { dayWidgets.add(const SizedBox()); }
                      for (int day = 1; day <= daysInMonth; day++) {
                        final date = DateTime(_currentMonth.year, _currentMonth.month, day);
                        final isFuture = date.isAfter(DateTime.now());
                        bool? status;
                        if (!isFuture) { status = attendanceProvider.getAttendanceStatus(date, widget.student.id); }
                        Color bgColor = Theme.of(context).scaffoldBackgroundColor;
                        Color textColor = Theme.of(context).colorScheme.onSurface;
                        Color borderColor = Theme.of(context).colorScheme.outline;
                        if (!isFuture) {
                          if (status == true) {
                            bgColor = const Color(0xFF10B981).withOpacity(0.1); textColor = const Color(0xFF10B981); borderColor = const Color(0xFF10B981).withOpacity(0.2);
                          } else if (status == false) {
                            bgColor = Theme.of(context).colorScheme.error.withOpacity(0.1); textColor = Theme.of(context).colorScheme.error; borderColor = Theme.of(context).colorScheme.error.withOpacity(0.2);
                          }
                        }
                        dayWidgets.add(Container(margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)), child: Center(child: Text('$day', style: GoogleFonts.inter(color: isFuture ? Theme.of(context).colorScheme.outline : textColor, fontWeight: isFuture ? FontWeight.normal : FontWeight.w700, fontSize: 14)))));
                      }
                      return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 7, children: dayWidgets);
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Legend (Inlined)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(children: [Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)), const SizedBox(width: 8), Text('Present', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w500))]),
                      const SizedBox(width: 24),
                      Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, shape: BoxShape.circle)), const SizedBox(width: 8), Text('Absent', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w500))]),
                      const SizedBox(width: 24),
                      Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: Theme.of(context).colorScheme.outlineVariant, shape: BoxShape.circle)), const SizedBox(width: 8), Text('None', style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w500))]),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

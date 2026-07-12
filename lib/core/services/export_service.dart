import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/task_model.dart';
import '../../data/models/letter_model.dart';
import '../../data/models/reference_letter_model.dart';
import '../../data/models/staff_model.dart';

class ExportService {
  static Future<Directory> _getExportDirectory() async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    Directory exportDir = Directory('${appDocDir.path}/fluentian_exports');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    return exportDir;
  }

  static Future<void> _showSuccessMessage(BuildContext context, String filePath) async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported successfully to: $filePath'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Open',
            textColor: Colors.white,
            onPressed: () => OpenFilex.open(filePath),
          ),
        ),
      );
    }
  }

  static Future<void> _showErrorMessage(BuildContext context, String message) async {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  static Future<void> exportBudgetToPdf(BuildContext context, List<BudgetModel> budgets) async {
    try {
      final pdf = pw.Document();
      final currencyFormat = NumberFormat('#,##0.00');
      final dateFormat = DateFormat('MMM d, yyyy');

      pdf.addPage(
        pw.Page(
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Budget Report',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: [
                    'Date',
                    'Type',
                    'Category',
                    'Amount',
                    'Payment Method',
                    'Added By',
                    'Note',
                  ],
                  data: budgets.map((budget) {
                    return [
                      dateFormat.format(budget.date),
                      budget.type == BudgetType.income ? 'Income' : 'Expense',
                      budget.category,
                      '${budget.type == BudgetType.income ? '+' : '-'}${currencyFormat.format(budget.amount)}',
                      budget.paymentMethod,
                      budget.addedBy,
                      budget.note ?? '-',
                    ];
                  }).toList(),
                ),
              ],
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Budget Report',
        fileName: 'budget_report_$timestamp.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(pdfBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export PDF: $e');
    }
  }

  static Future<void> exportBudgetToExcel(BuildContext context, List<BudgetModel> budgets) async {
    try {
      final excel = Excel.createExcel();
      excel.delete('Sheet1');
      final sheet = excel['Budget Report'];
      final currencyFormat = NumberFormat('#,##0.00');
      final dateFormat = DateFormat('MMM d, yyyy');

      sheet.appendRow([
        'Date',
        'Type',
        'Category',
        'Amount',
        'Payment Method',
        'Added By',
        'Note',
      ]);

      for (var budget in budgets) {
        sheet.appendRow([
          dateFormat.format(budget.date),
          budget.type == BudgetType.income ? 'Income' : 'Expense',
          budget.category,
          currencyFormat.format(budget.amount),
          budget.paymentMethod,
          budget.addedBy,
          budget.note ?? '',
        ]);
      }

      final fileBytes = excel.encode();
      if (fileBytes == null) {
        await _showErrorMessage(context, 'Failed to generate Excel file');
        return;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Budget Report',
        fileName: 'budget_report_$timestamp.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(fileBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export Excel: $e');
    }
  }

  static Future<void> exportTasksToPdf(BuildContext context, List<TaskModel> tasks) async {
    try {
      final pdf = pw.Document();
      final dateFormat = DateFormat('MMM d, yyyy');

      pdf.addPage(
        pw.Page(
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Tasks Report',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: [
                    'Title',
                    'Description',
                    'Assignee',
                    'Priority',
                    'Due Date',
                    'Status',
                  ],
                  data: tasks.map((task) {
                    String priorityText;
                    switch (task.priority) {
                      case TaskPriority.low:
                        priorityText = 'Low';
                        break;
                      case TaskPriority.medium:
                        priorityText = 'Medium';
                        break;
                      case TaskPriority.high:
                        priorityText = 'High';
                        break;
                      case TaskPriority.urgent:
                        priorityText = 'Urgent';
                        break;
                    }
                    return [
                      task.title,
                      task.description,
                      task.assigneeName,
                      priorityText,
                      dateFormat.format(task.dueDate),
                      task.status.label,
                    ];
                  }).toList(),
                ),
              ],
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Tasks Report',
        fileName: 'tasks_report_$timestamp.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(pdfBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export PDF: $e');
    }
  }

  static Future<void> exportTasksToExcel(BuildContext context, List<TaskModel> tasks) async {
    try {
      final excel = Excel.createExcel();
      excel.delete('Sheet1');
      final sheet = excel['Tasks Report'];
      final dateFormat = DateFormat('MMM d, yyyy');

      sheet.appendRow([
        'Title',
        'Description',
        'Assignee',
        'Priority',
        'Due Date',
        'Status',
      ]);

      for (var task in tasks) {
        String priorityText;
        switch (task.priority) {
          case TaskPriority.low:
            priorityText = 'Low';
            break;
          case TaskPriority.medium:
            priorityText = 'Medium';
            break;
          case TaskPriority.high:
            priorityText = 'High';
            break;
          case TaskPriority.urgent:
            priorityText = 'Urgent';
            break;
        }
        sheet.appendRow([
          task.title,
          task.description,
          task.assigneeName,
          priorityText,
          dateFormat.format(task.dueDate),
          task.status.label,
        ]);
      }

      final fileBytes = excel.encode();
      if (fileBytes == null) {
        await _showErrorMessage(context, 'Failed to generate Excel file');
        return;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Tasks Report',
        fileName: 'tasks_report_$timestamp.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(fileBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export Excel: $e');
    }
  }

  static Future<void> exportStaffToPdf(BuildContext context, List<StaffModel> staff) async {
    try {
      final pdf = pw.Document();
      final dateFormat = DateFormat('MMM d, yyyy');

      pdf.addPage(
        pw.Page(
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Staff & Interns Report',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: [
                    'Name',
                    'Email',
                    'Phone',
                    'Role',
                    'Department',
                    'Type',
                    'Status',
                  ],
                  data: staff.map((s) {
                    return [
                      s.fullName,
                      s.email,
                      s.phone ?? '-',
                      s.role,
                      s.department,
                      s.staffType == StaffType.intern ? 'Intern' : 'Staff',
                      s.isActive ? 'Active' : 'Inactive',
                    ];
                  }).toList(),
                ),
              ],
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Staff Report',
        fileName: 'staff_report_$timestamp.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(pdfBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export PDF: $e');
    }
  }

  static Future<void> exportStaffToExcel(BuildContext context, List<StaffModel> staff) async {
    try {
      final excel = Excel.createExcel();
      excel.delete('Sheet1');
      final sheet = excel['Staff Report'];
      final dateFormat = DateFormat('MMM d, yyyy');

      sheet.appendRow([
        'Name',
        'Email',
        'Phone',
        'Role',
        'Department',
        'Type',
        'Status',
      ]);

      for (var s in staff) {
        sheet.appendRow([
          s.fullName,
          s.email,
          s.phone ?? '',
          s.role,
          s.department,
          s.staffType == StaffType.intern ? 'Intern' : 'Staff',
          s.isActive ? 'Active' : 'Inactive',
        ]);
      }

      final fileBytes = excel.encode();
      if (fileBytes == null) {
        await _showErrorMessage(context, 'Failed to generate Excel file');
        return;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Staff Report',
        fileName: 'staff_report_$timestamp.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsBytes(fileBytes);
        await _showSuccessMessage(context, outputPath);
      }
    } catch (e) {
      await _showErrorMessage(context, 'Failed to export Excel: $e');
    }
  }
}

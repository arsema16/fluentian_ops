// lib/data/models/budget_model.dart

enum BudgetType { income, expense }

extension BudgetTypeExt on BudgetType {
  String get label => this == BudgetType.income ? 'Income' : 'Expense';
  static BudgetType fromString(String v) =>
      v == 'income' ? BudgetType.income : BudgetType.expense;
}

class BudgetModel {
  final String id;
  final BudgetType type;
  final double amount;
  final String category;
  final String paymentMethod;
  final DateTime date;
  final String? note;
  final String? receiptPath;
  final String addedBy;
  final DateTime createdAt;

  const BudgetModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.date,
    this.note,
    this.receiptPath,
    required this.addedBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'category': category,
        'payment_method': paymentMethod,
        'date': date.toIso8601String(),
        'note': note,
        'receipt_path': receiptPath,
        'added_by': addedBy,
        'created_at': createdAt.toIso8601String(),
      };

  factory BudgetModel.fromMap(Map<String, dynamic> map) => BudgetModel(
        id: map['id'] as String,
        type: BudgetTypeExt.fromString(map['type'] as String),
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        paymentMethod: map['payment_method'] as String,
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String?,
        receiptPath: map['receipt_path'] as String?,
        addedBy: map['added_by'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  static const List<String> expenseCategories = [
    'Office Supplies',
    'Utilities',
    'Salaries',
    'Travel',
    'Marketing',
    'Equipment',
    'Software',
    'Training',
    'Miscellaneous',
  ];

  static const List<String> incomeCategories = [
    'Project Revenue',
    'Consulting',
    'Grants',
    'Donations',
    'Other Income',
  ];

  static const List<String> paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Cheque',
    'Mobile Payment',
  ];
}

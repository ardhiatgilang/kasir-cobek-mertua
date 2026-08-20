import 'package:flutter/material.dart';

class ExpenseFormResult {
  const ExpenseFormResult({required this.description, required this.amount, required this.expenseDate});
  final String description;
  final double amount;
  final DateTime expenseDate;
}

Future<ExpenseFormResult?> showExpenseFormDialog(BuildContext context) {
  final formKey = GlobalKey<FormState>();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  var expenseDate = DateTime.now();

  return showDialog<ExpenseFormResult>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Catat Pengeluaran'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Keterangan'),
                autofocus: true,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Keterangan wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Jumlah (Rp)', prefixText: 'Rp '),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final value = double.tryParse(v ?? '');
                  if (value == null || value <= 0) return 'Masukkan jumlah yang valid';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal'),
                subtitle: Text('${expenseDate.day}/${expenseDate.month}/${expenseDate.year}'),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: expenseDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => expenseDate = picked);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(context).pop(ExpenseFormResult(
                description: descriptionController.text.trim(),
                amount: double.parse(amountController.text),
                expenseDate: expenseDate,
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:tinance/transaction_model.dart';
import 'package:intl/intl.dart';

class TransactionDetailScreen extends StatelessWidget {

  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  String formatCurrency(String amount) {
    double value = double.parse(amount);
    return NumberFormat.currency(symbol: "₦").format(value);
  }

  @override
  Widget build(BuildContext context) {

    Color color = transaction.isCredit ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Transaction Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              transaction.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              transaction.subtitle,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            Text(
              formatCurrency(transaction.amount),
              style: TextStyle(
                fontSize: 28,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),

          ],
        ),
      ),
    );
  }
}
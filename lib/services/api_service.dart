import 'package:tinance/transaction_model.dart';

class ApiService {
  Future<List<TransactionModel>> fetchTransactions() async {

    await Future.delayed(const Duration(seconds: 2));

    return [
      TransactionModel(
        title: "Salary",
        subtitle: "Company Ltd",
        amount: "100000",
        isCredit: true,
      ),
      TransactionModel(
        title: "Netflix",
        subtitle: "Subscription",
        amount: "4500",
        isCredit: false,
      ),
      TransactionModel(
        title: "Groceries",
        subtitle: "Supermarket",
        amount: "12000",
        isCredit: false,
      ),
    ];
  }
}
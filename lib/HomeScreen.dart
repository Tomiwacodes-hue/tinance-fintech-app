import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'transaction_model.dart';
import '../services/api_service.dart';
import '../screens/transaction_detail_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();

  String userName = "User";
  bool hideBalance = false;
  bool isLoading = false;
  int _currentIndex = 0;

  List<TransactionModel> transactions = [];

  @override
  void initState() {
    super.initState();

    transactions = [
      TransactionModel(
        title: "Direct deposit",
        subtitle: "Add money · NGN wallet",
        amount: "4000",
        isCredit: true,
      ),
      TransactionModel(
        title: "Bill subscription",
        subtitle: "USD wallet · Bill",
        amount: "2000",
        isCredit: false,
      ),
    ];
  }

  Future<void> refreshTransactions() async {
    await Future.delayed(const Duration(seconds: 2));
    setState(() {});
  }

  String formatCurrency(String amount) {
    try {
      double value = double.parse(amount);
      return NumberFormat.currency(symbol: "₦").format(value);
    } catch (e) {
      return amount;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pages for BottomNavigationBar
    final List<Widget> pages = [
      buildHomeContent(context),
      walletScreen(),
      convertScreen(),
      cardScreen(),
      earnScreen(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Wallet"),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: "Convert"),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: "Card"),
          BottomNavigationBarItem(icon: Icon(Icons.diamond), label: "Earn"),
        ],
      ),
    );
  }

  Widget buildHomeContent(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refreshTransactions,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 20),
            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Stack(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.purple,
                          radius: 18,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            height: 10,
                            width: 10,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Hi $userName",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          hideBalance = !hideBalance;
                        });
                      },
                      icon: Icon(
                        hideBalance ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                    const Icon(Icons.notifications_none),
                    IconButton(
                      icon: const Icon(Icons.brightness_6),
                      onPressed: widget.toggleTheme,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            /// BALANCE CARDS
            Row(
              children: [
                Expanded(
                  child: balanceCard(flag: "🇳🇬", amount: "20000", currency: "NGN"),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: balanceCard(flag: "🇬🇧", amount: "7000", currency: "GBP"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            /// ACTION BUTTONS
            Row(
              children: [
                Expanded(
                  child: actionButton(icon: Icons.add, label: "Add money"),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: actionButton(icon: Icons.send, label: "Send money"),
                ),
              ],
            ),
            const SizedBox(height: 25),
            /// SERVICES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                serviceIcon(Icons.phone, "Airtime"),
                serviceIcon(Icons.wifi, "Data"),
                serviceIcon(Icons.receipt_long, "Bills"),
                serviceIcon(Icons.more_horiz, "More"),
              ],
            ),
            const SizedBox(height: 30),
            /// SPENDING CHART
            const Text(
              "Spending Analytics",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            spendingChart(),
            const SizedBox(height: 20),
            const Text(
              "Recent transactions",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            /// TRANSACTION LIST
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];
                return Dismissible(
                  key: Key(tx.title + index.toString()),
                  onDismissed: (direction) {
                    final removedTx = transactions[index];
                    setState(() {
                      transactions.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${removedTx.title} deleted"),
                        action: SnackBarAction(
                          label: "Undo",
                          onPressed: () {
                            setState(() {
                              transactions.insert(index, removedTx);
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: transactionTile(tx),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget walletScreen() => const Center(child: Text("Wallet Screen coming soon", style: TextStyle(fontSize: 22)));
  Widget convertScreen() => const Center(child: Text("Convert Currency coming soon", style: TextStyle(fontSize: 22)));
  Widget cardScreen() => const Center(child: Text("Card Management coming soon", style: TextStyle(fontSize: 22)));
  Widget earnScreen() => const Center(child: Text("Earn Rewards coming soon", style: TextStyle(fontSize: 22)));

  /// BALANCE CARD
  Widget balanceCard({required String flag, required String amount, required String currency}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [Colors.purple.shade400, Colors.purple.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(flag, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 10),
          const Text("Balance", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 5),
          Text(hideBalance ? "••••••" : formatCurrency(amount),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(currency, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  /// ACTION BUTTON
  Widget actionButton({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Icon(icon, color: Colors.purple), const SizedBox(width: 6), Text(label, style: const TextStyle(color: Colors.purple))],
      ),
    );
  }

  /// SERVICE ICON
  Widget serviceIcon(IconData icon, String label) {
    return Column(
      children: [CircleAvatar(radius: 22, backgroundColor: Colors.purple.withOpacity(0.2), child: Icon(icon, color: Colors.purple)), const SizedBox(height: 5), Text(label)],
    );
  }

  /// TRANSACTION TILE (CLICKABLE & ANIMATED)
  Widget transactionTile(TransactionModel tx) {
    Color color = tx.isCredit ? Colors.green : Colors.red;
    IconData icon = tx.isCredit ? Icons.arrow_downward : Icons.arrow_upward;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: GestureDetector(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: tx)));
        },
        child: ListTile(
          leading: CircleAvatar(backgroundColor: color.withOpacity(0.2), child: Icon(icon, color: color)),
          title: Text(tx.title),
          subtitle: Text(tx.subtitle),
          trailing: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
            child: Text(
              hideBalance ? "••••••" : (tx.isCredit ? "+${formatCurrency(tx.amount)}" : "-${formatCurrency(tx.amount)}"),
              key: ValueKey(hideBalance),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  /// SPENDING CHART
  Widget spendingChart() {
    double income = 0;
    double expense = 0;

    for (var tx in transactions) {
      double amount = double.tryParse(tx.amount) ?? 0;
      if (tx.isCredit) {
        income += amount;
      } else {
        expense += amount;
      }
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)),
      child: PieChart(PieChartData(sections: [
        PieChartSectionData(
            value: income,
            color: Colors.green,
            title: "Income",
            radius: 50,
            titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        PieChartSectionData(
            value: expense,
            color: Colors.red,
            title: "Expense",
            radius: 50,
            titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ])),
    );
  }
}
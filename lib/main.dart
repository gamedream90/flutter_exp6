import 'package:flutter/material.dart';
import 'db_helper.dart';

void main() {
  runApp(BankAccountApp());
}

class BankAccountApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bank Account Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: BankAccountScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BankAccountScreen extends StatefulWidget {
  @override
  _BankAccountScreenState createState() => _BankAccountScreenState();
}

class _BankAccountScreenState extends State<BankAccountScreen> {
  final DBHelper _dbHelper = DBHelper();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();

  List<Map<String, dynamic>> _accounts = [];
  double _totalBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final data = await _dbHelper.getAccounts();
    final total = await _dbHelper.getTotalBalance();
    setState(() {
      _accounts = data;
      _totalBalance = total;
    });
  }

  Future<void> _addAccount() async {
    String name = _nameController.text.trim();
    String balanceText = _balanceController.text.trim();

    if (name.isEmpty || balanceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    double? balance = double.tryParse(balanceText);
    if (balance == null || balance < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter a valid balance")),
      );
      return;
    }

    await _dbHelper.insertAccount({
      'accountHolder': name,
      'balance': balance,
    });

    _nameController.clear();
    _balanceController.clear();

    await _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Simple Bank Account Manager"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Add New Account",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Account Holder Name",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _balanceController,
              decoration: InputDecoration(
                labelText: "Initial Balance",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addAccount,
              child: Text("Save Account"),
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48)),
            ),
            Divider(height: 30),
            Text(
              "Accounts Summary",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: _accounts.isEmpty
                  ? Center(child: Text("No accounts found"))
                  : ListView.builder(
                      itemCount: _accounts.length,
                      itemBuilder: (context, index) {
                        final acc = _accounts[index];
                        final isLowBalance = acc['balance'] == 0.0;

                        return Card(
                          color: isLowBalance
                              ? Colors.red[50]
                              : Colors.green[50],
                          child: ListTile(
                            title: Text(
                              acc['accountHolder'],
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                              "Balance: ₹${acc['balance'].toStringAsFixed(2)}",
                              style: TextStyle(
                                  color: isLowBalance
                                      ? Colors.red
                                      : Colors.black87),
                            ),
                            trailing: isLowBalance
                                ? Text(
                                    "Low Balance!",
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Money in Bank:",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    "₹${_totalBalance.toStringAsFixed(2)}",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.blueAccent),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

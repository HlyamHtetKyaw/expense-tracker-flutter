import 'package:scoped_model/scoped_model.dart';
import 'package:flutter/material.dart';
import 'Expense.dart';
import 'ExpenseListModel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final expenses = ExpenseListModel();
  runApp(ScopedModel<ExpenseListModel>(model: expenses, child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MyHomePage(title: "Expense Tracker"),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final String title;

  const MyHomePage({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(this.title)),
      body: ScopedModelDescendant<ExpenseListModel>(
        builder: (context, child, expenses) {
          return ListView.separated(
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(
                  title: Text(
                    "Total expense: " + expenses.totalExpense.toString(),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                );
              } else {
                index = index - 1;
                return Dismissible(
                  key: Key(expenses.items[index].id.toString()),
                  onDismissed: (direction) {
                    expenses.delete(expenses.items[index]);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Item with id, " +
                              expenses.items[index].id.toString() +
                              " is dismissed",
                        ),
                      ),
                    );
                  },
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FormPage(
                            id: expenses.items[index].id,
                            expenses: expenses,  // Correctly passing the 'expenses' object here
                          ),
                        ),
                      );
                    },
                    leading: Icon(Icons.monetization_on),
                    trailing: Icon(Icons.keyboard_arrow_right),
                    title: Text(
                      expenses.items[index].category +
                          ": " +
                          expenses.items[index].amount.toString() +
                          "\nspent on " +
                          expenses.items[index].formattedDate,
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                );
              }
            },
            separatorBuilder: (context, index) {
              return Divider();
            },
            itemCount: expenses.items == null ? 1 : expenses.items.length + 1,
          );
        },
      ),
      floatingActionButton: ScopedModelDescendant<ExpenseListModel>(
        builder: (context, child, expenses) {
          return FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FormPage(
                    id: 0,  // id 0 for new entry
                    expenses: expenses,  // Pass expenses object here as well
                  ),
                ),
              );
            },
            tooltip: "Add Expense",
            child: Icon(Icons.add),
          );
        },
      ),
    );
  }
}


class FormPage extends StatefulWidget {
  FormPage({Key? key, required this.id, required this.expenses}) : super(key: key);
  final int id;
  final ExpenseListModel expenses;

  @override
  _FormPageState createState() => _FormPageState(id: id, expenses: expenses);
}

class _FormPageState extends State<FormPage> {
  _FormPageState({Key? key, required this.id, required this.expenses});

  final int id;
  final ExpenseListModel expenses;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final formKey = GlobalKey<FormState>();

  late double _amount;
  late DateTime _date;
  late String _category;

  void _submit() {
    final form = formKey.currentState;
    if (form!.validate()) {
      form.save();
      if (this.id == 0)
        expenses.add(Expense(0, _amount, _date, _category));
      else
        expenses.update(Expense(this.id, _amount, _date, _category));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: Text('Enter expense details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              // Amount Input
              TextFormField(
                style: TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  icon: Icon(Icons.monetization_on),
                  labelText: 'Amount',
                  labelStyle: TextStyle(fontSize: 18),
                ),
                validator: (val) {
                  RegExp regex = RegExp(r'^[1-9]\d*(\.\d+)?$');
                  if (val == null || !regex.hasMatch(val))
                    return 'Enter a valid number';
                  else
                    return null;
                },
                initialValue: id == 0
                    ? ''
                    : expenses.byId(id)?.amount.toString(),
                onSaved: (val) => _amount = double.parse(val!),
              ),

              // Date Input
              TextFormField(
                style: TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  icon: Icon(Icons.calendar_today),
                  hintText: 'Enter date (YYYY-MM-DD)',
                  labelText: 'Date',
                  labelStyle: TextStyle(fontSize: 18),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Enter a valid date';
                  }
                  try {
                    _date = DateTime.parse(val);
                  } catch (e) {
                    return 'Enter a valid date';
                  }
                  return null;
                },
                onSaved: (val) => _date = DateTime.parse(val!),
                initialValue: id == 0
                    ? ''
                    : expenses.byId(id)?.formattedDate,
                keyboardType: TextInputType.datetime,
              ),

              // Category Input
              TextFormField(
                style: TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  icon: Icon(Icons.category),
                  labelText: 'Category',
                  labelStyle: TextStyle(fontSize: 18),
                ),
                onSaved: (val) => _category = val!,
                initialValue: id == 0 ? '' : expenses.byId(id)?.category,
              ),

              // Submit Button
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


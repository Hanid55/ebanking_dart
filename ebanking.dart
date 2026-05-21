
import 'dart:io';
class Transaction
{
final String type;
final double amount;
DateTime date;
Transaction(this.type, this.amount) : date =DateTime.now();
@override
String toString(){
    return '[${date.day}/${date.month}/${date.year}] $type: \$${amount.toStringAsFixed(2)}';

}

}
abstract class Account
{
    String _accountNumber;
    String _holderName;
    double _balance;
    final List<Transaction> _transactions =[];
    Account(this._accountNumber, this._holderName,this._balance);
    String get accountNumber => _accountNumber;
    String get holderName => _holderName;
    double get balance => _balance;
    set holderName(String name)
    {
        if(name.isEmpty)
        {
            print("This field cannot be empty");
        }
        else
        {
            _holderName = name;
        }
    }
    void deposit(double amount)
    {
        if(amount <=0)
        {
            print("This field cannot be negative or zero");
            return;
        }
        _balance +=amount;
        _transactions.add(Transaction('Deposit',amount));
        print("[INFO] Successfully deposited \$${amount.toStringAsFixed(2)}");
    }
     bool withdraw(double amount);
 
  void recordTransferOut(double amount, String toAccount) {
    _balance -= amount;
    _transactions.add(Transaction('Transfer Out   -\$${amount.toStringAsFixed(2)}',amount));
  }
 
  void recordTransferIn(double amount, String fromAccount) {
    _balance += amount;
    _transactions.add(Transaction('Transfer In    +\$${amount.toStringAsFixed(2)}',amount));  
  }
 
    void showStatement() {
    print('\n  ── Mini Statement ────────────────────────────');
    print('  Account : $_accountNumber');
    print('  Holder  : $_holderName');
    print('  Balance : \$${_balance.toStringAsFixed(2)}');
    print('  Type    : ${accountType()}');
    print('\n  Transactions:');
    if (_transactions.isEmpty) {
      print('  No transactions yet.');
    } else {
      for (var t in _transactions) {
        print(t);
      }
    }
    print('  ─────────────────────────────────────────────\n');
  }
   
    String accountType();
   void recordWithdrawal(double amount)
   {
    _balance -=amount;
    _transactions.add(Transaction('Withdrawal',amount));
    print("[INFO] Successfully withdrew \$${amount.toStringAsFixed(2)}");
   }
    
}
class SavingsAccount extends Account
{
  static const double _minBalance = 50.0;
  SavingsAccount(String accountNumber, String holderName, double balance,)
      : super(accountNumber, holderName, balance);
      @override
  bool withdraw(double amount) {
    if (amount <= 0) {
      print('  [ERROR] Withdrawal amount must be positive!');
      return false;
    }
    if (amount > balance) {
      print('  [ERROR] Insufficient funds!');
      return false;
    }
    if ((balance - amount) < _minBalance) {
      print('  [ERROR] Cannot go below minimum balance of \$$_minBalance!');
      return false;
    }
    recordWithdrawal(amount);
    print('  [INFO] Withdrew \$${amount.toStringAsFixed(2)} successfully.');
    return true;
  }
  @override
  String accountType() => 'Savings Account';
}
class CurrentAccount extends Account{
 final double _overdraft;
 CurrentAccount(String accountNumber, String holderName, double balance, this._overdraft) : super(accountNumber, holderName, balance);
  @override
  bool withdraw(double amount) {
    if (amount <= 0) {
      print('  [ERROR] Withdrawal amount must be positive!');
      return false;
    }
    if ((balance - amount) < -_overdraft) {
      print('  [ERROR] Exceeds overdraft limit of \$$_overdraft!');
      return false;
    }
    recordWithdrawal(amount);
    print('  [INFO] Withdrew \$${amount.toStringAsFixed(2)} successfully.');
    if (balance < 0) {
      print('  [WARNING] Account is in overdraft! Balance: \$${balance.toStringAsFixed(2)}');
    }
    return true;
  }
 
  @override
  String accountType() => 'Current Account (Overdraft limit: \$$_overdraft)';
}
 
String readText(String prompt) {
  stdout.write(prompt);
  return stdin.readLineSync()?.trim() ?? '';
}
 
double readAmount(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    final value = double.tryParse(input);
    if (value != null) return value;
    print('  [ERROR] Invalid number. Try again.');
  }
}
 
int readChoice(String prompt, int min, int max) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    final value = int.tryParse(input);
    if (value != null && value >= min && value <= max) return value;
    print('  [ERROR] Enter a number between $min and $max.');
  }
}
Account? createAccount() {
  print('\n── Open new account ─────────────────────────────');
  final num  = readText('  Account number : ');
  final name = readText('  Holder name    : ');
  final bal  = readAmount('  Opening balance: \$');
 
  print('\n  Account type:');
  print('    [1] Savings Account  (minimum balance \$50)');
  print('    [2] Current Account  (overdraft allowed)');
  print('    [0] Cancel');
  final type = readChoice('  Select [0-2]: ', 0, 2);
 
  if (type == 0) return null;
 
  if (type == 1) {
    print('  [INFO] Savings account "$num" created for $name!\n');
    return SavingsAccount(num, name, bal);
  } else {
    final overdraft = readAmount('  Overdraft limit: \$');
    print('  [INFO] Current account "$num" created for $name!\n');
    return CurrentAccount(num, name, bal, overdraft);
  }
}
void accountMenu(Account acc, List<Account> allAccounts) {
  while (true) {
    print('\n════════════════════════════════════════════════');
    print('  ${acc.accountNumber} · ${acc.holderName}');
    print('  Balance: \$${acc.balance.toStringAsFixed(2)}  │  ${acc.accountType()}');
    print('════════════════════════════════════════════════');
    print('  [1] Deposit');
    print('  [2] Withdraw');
    print('  [3] Transfer to another account');
    print('  [4] View statement');
    print('  [0] Back');
    print('════════════════════════════════════════════════');
 
    final choice = readChoice('  Select [0-4]: ', 0, 4);
 
    switch (choice) {
      case 1:
        print('\n── Deposit ──────────────────────────────────────');
        final amt = readAmount('  Amount: \$');
        acc.deposit(amt);
 
      case 2:
        print('\n── Withdraw ─────────────────────────────────────');
        final amt = readAmount('  Amount: \$');
        acc.withdraw(amt);
 
      case 3:
        final others = allAccounts.where((a) => a != acc).toList();
        if (others.isEmpty) {
          print('  [ERROR] No other accounts to transfer to.');
          break;
        }
        print('\n── Transfer to ──────────────────────────────────');
        for (var i = 0; i < others.length; i++) {
          print('  [${i + 1}] ${others[i].accountNumber} · ${others[i].holderName}'
              ' (${others[i].accountType().split(' ').first}) '
              '— \$${others[i].balance.toStringAsFixed(2)}');
        }
        print('  [0] Cancel');
        final pick = readChoice('  Select: ', 0, others.length);
        if (pick == 0) break;
        final target = others[pick - 1];
        final amt = readAmount('  Transfer amount: \$');
        final ok = acc.withdraw(amt);
        if (ok) {
          acc.recordTransferOut(amt, target.accountNumber);
          target.recordTransferIn(amt, acc.accountNumber);
          print('  [INFO] \$${amt.toStringAsFixed(2)} transferred to ${target.holderName} (${target.accountNumber}).');
        }
 
      case 4:
        acc.showStatement();
 
      case 0:
        return;
    }
  }
}
void showMainMenu(List<Account> accounts) {
  print('\n════════════════════════════════════════════════');
  print('            DART BANKING SYSTEM                 ');
  print('════════════════════════════════════════════════');
 
  if (accounts.isEmpty) {
    print('  No accounts yet.\n');
  } else {
    print('  Accounts:');
    for (var i = 0; i < accounts.length; i++) {
      print('  [${i + 1}] ${accounts[i].accountNumber} · ${accounts[i].holderName}'
          ' · \$${accounts[i].balance.toStringAsFixed(2)}'
          ' (${accounts[i].accountType().split(' ').first})');
    }
    print('');
  }
 
  print('  [A] Open a new account');
  print('  [0] Exit');
  print('════════════════════════════════════════════════');
}
 
void main() {
  final List<Account> accounts = [];
 
  while (true) {
    showMainMenu(accounts);
 
    stdout.write('  Select: ');
    final raw = stdin.readLineSync()?.trim().toUpperCase() ?? '';
 
    if (raw == '0') {
      print('\n  Thank you for banking with us. Goodbye!\n');
      break;
    }
 
    if (raw == 'A') {
      final acc = createAccount();
      if (acc != null) accounts.add(acc);
      continue;
    }
 
    final idx = int.tryParse(raw);
    if (idx != null && idx >= 1 && idx <= accounts.length) {
      accountMenu(accounts[idx - 1], accounts);
    } else {
      print('  [ERROR] Invalid option.');
    }
  }
}
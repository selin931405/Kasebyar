import 'package:material_ui/material_ui.dart';

void main() => runApp(const KasebyarApp());

const Color forest = Color(0xFF174D3A);
const Color mint = Color(0xFFEAF3EE);
const Color gold = Color(0xFFE7B85B);
const Color ink = Color(0xFF17231D);
const Color muted = Color(0xFF77827B);

class KasebyarApp extends StatelessWidget {
  const KasebyarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کاسب‌یار',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF7F9F7),
        colorScheme: ColorScheme.fromSeed(seedColor: forest, primary: forest),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9F7),
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE4EAE5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE4EAE5)),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  // اطلاعات از ابتدا خالی هستند؛ کاربر اطلاعات واقعی کسب‌وکارش را ثبت می‌کند.
  final List<Customer> customers = [];
  final List<BusinessEntry> entries = [];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(customers: customers, entries: entries, onAdd: _addEntry, onAddCustomer: _addCustomer),
      CustomersPage(customers: customers, onAdd: _addCustomer),
      TransactionsPage(entries: entries, onAdd: _addEntry),
      ReportsPage(entries: entries),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.storefront_rounded, color: gold),
          ),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('کاسب‌یار', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            Text('همراه مدیریت کسب‌وکار', style: TextStyle(fontSize: 11, color: muted)),
          ]),
        ]),
        actions: [
          IconButton(
            tooltip: 'اعلان‌ها',
            onPressed: () => _message('فعلاً اعلان تازه‌ای ندارید.'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(index: selected, children: pages),
      floatingActionButton: selected == 1 || selected == 2
          ? FloatingActionButton(
              onPressed: selected == 1 ? _addCustomer : _addEntry,
              backgroundColor: forest,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        backgroundColor: Colors.white,
        indicatorColor: mint,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'مشتریان'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'تراکنش‌ها'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'گزارش‌ها'),
        ],
      ),
    );
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  Future<void> _addCustomer() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final result = await showDialog<Customer>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن مشتری'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'نام مشتری یا فروشگاه')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره تماس')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          FilledButton(onPressed: () {
            if (name.text.trim().isNotEmpty) {
              Navigator.pop(context, Customer(name.text.trim(), phone.text.trim(), '۰'));
            }
          }, child: const Text('ثبت مشتری')),
        ],
      ),
    );
    if (result != null) setState(() => customers.insert(0, result));
  }

  Future<void> _addEntry() async {
    final title = TextEditingController();
    final amount = TextEditingController();
    bool income = true;
    final result = await showDialog<BusinessEntry>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
        title: const Text('ثبت تراکنش'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'عنوان تراکنش')),
          const SizedBox(height: 12),
          TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'مبلغ (تومان)')),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('دریافت'), icon: Icon(Icons.arrow_downward)),
              ButtonSegment(value: false, label: Text('پرداخت'), icon: Icon(Icons.arrow_upward)),
            ],
            selected: {income},
            onSelectionChanged: (v) => refresh(() => income = v.first),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          FilledButton(onPressed: () {
            if (title.text.trim().isNotEmpty && amount.text.trim().isNotEmpty) {
              Navigator.pop(context, BusinessEntry(title.text.trim(), 'همین الان', amount.text.trim(), income));
            }
          }, child: const Text('ثبت')),
        ],
      )),
    );
    if (result != null) setState(() => entries.insert(0, result));
  }
}

class Customer {
  Customer(this.name, this.phone, this.balance);
  final String name, phone, balance;
}

class BusinessEntry {
  BusinessEntry(this.title, this.date, this.amount, this.income);
  final String title, date, amount;
  final bool income;
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.customers, required this.entries, required this.onAdd, required this.onAddCustomer});
  final List<Customer> customers;
  final List<BusinessEntry> entries;
  final VoidCallback onAdd;
  final VoidCallback onAddCustomer;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [forest, Color(0xFF28664D)], begin: Alignment.topRight, end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('نمای کلی کسب‌وکار', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          const Text('امروز، روز خوبیه برای\nمدیریت بهتر کسب‌وکارت!', style: TextStyle(color: Colors.white, fontSize: 21, height: 1.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _heroStat('فروش ثبت‌شده', '۰', Icons.trending_up)),
            Container(width: 1, height: 45, color: Colors.white24),
            Expanded(child: _heroStat('تعداد مشتریان', customers.length.toString(), Icons.people_alt_outlined)),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const SectionHeading('دسترسی سریع', subtitle: 'کارهای پرکاربردت را سریع انجام بده'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _QuickAction(icon: Icons.add_card_rounded, title: 'ثبت دریافت', color: forest, onTap: onAdd)),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.person_add_alt_1, title: 'مشتری جدید', color: const Color(0xFFB27B22), onTap: onAddCustomer)),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.inventory_2_outlined, title: 'ثبت هزینه', color: const Color(0xFF527A9A), onTap: onAdd)),
      ]),
      const SizedBox(height: 22),
      const SectionHeading('آخرین تراکنش‌ها', subtitle: 'آخرین تغییرات مالی کسب‌وکارت'),
      const SizedBox(height: 8),
      if (entries.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(child: Text('هنوز تراکنشی ثبت نکرده‌ای. اطلاعات خودت را از اینجا وارد کن.', style: TextStyle(color: muted, fontSize: 12))),
        )
      else
        if (entries.isEmpty)
        const _EmptyState(message: 'هنوز تراکنشی ثبت نکرده‌ای.'),
      ...entries.take(4).map((e) => TransactionTile(entry: e)),
      const SizedBox(height: 18),
      const SectionHeading('یادآوری مهم', subtitle: 'اطلاعاتت را مرتب و به‌روز نگه دار'),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: const Color(0xFFFFF6E5), borderRadius: BorderRadius.circular(18)),
        child: const Row(children: [
          Icon(Icons.lightbulb_outline, color: Color(0xFF9A6B1C), size: 28),
          SizedBox(width: 12),
          Expanded(child: Text('برای اینکه گزارش‌های دقیق‌تری داشته باشی، دریافت‌ها و پرداخت‌هایت را همان روز ثبت کن.', style: TextStyle(height: 1.6, color: Color(0xFF71521F)))),
        ]),
      ),
    ],
  );

  Widget _heroStat(String label, String value, IconData icon) => Padding(
    padding: const EdgeInsets.only(top: 14, left: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: gold, size: 16), const SizedBox(width: 6), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11))]),
      const SizedBox(height: 7),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
      const Text('تومان', style: TextStyle(color: Colors.white60, fontSize: 10)),
    ]),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.color, required this.onTap});
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8EDE9))),
      child: Column(children: [
        CircleAvatar(backgroundColor: color.withValues(alpha: .10), child: Icon(icon, color: color)),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key, required this.customers, required this.onAdd});
  final List<Customer> customers;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    SectionHeading('مشتریان', subtitle: '${customers.length} مشتری ثبت‌شده'),
    const SizedBox(height: 14),
    if (customers.isEmpty)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: Text('هنوز مشتری‌ای ثبت نشده است. مشتری‌های خودت را اضافه کن.', style: TextStyle(color: muted))),
      ),
    if (customers.isEmpty)
      const _EmptyState(message: 'هنوز مشتری‌ای ثبت نکرده‌ای.'),
    ...customers.map((c) => Card(
      elevation: 0, color: Colors.white, margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: mint, child: Text(c.name.isNotEmpty ? c.name[0] : 'م', style: const TextStyle(color: forest, fontWeight: FontWeight.bold))),
        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(c.phone.isEmpty ? 'شماره تماس ثبت نشده' : c.phone),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Text('مانده حساب', style: TextStyle(fontSize: 10, color: muted)),
          Text('${c.balance} تومان', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: forest)),
        ]),
      ),
    )),
    OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.person_add_alt_1), label: const Text('افزودن مشتری')),
  ]);
}

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key, required this.entries, required this.onAdd});
  final List<BusinessEntry> entries;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const SectionHeading('تراکنش‌ها', subtitle: 'ثبت و پیگیری دریافت‌ها و پرداخت‌ها'),
    const SizedBox(height: 14),
    if (entries.isEmpty)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: Text('هنوز تراکنشی ثبت نشده است. دریافت‌ها و پرداخت‌های خودت را ثبت کن.', style: TextStyle(color: muted))),
      ),
    if (entries.isEmpty)
      const _EmptyState(message: 'هنوز تراکنشی ثبت نکرده‌ای.'),
    ...entries.map((e) => TransactionTile(entry: e)),
    const SizedBox(height: 12),
    FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('ثبت تراکنش جدید')),
  ]);
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, required this.entries});
  final List<BusinessEntry> entries;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const SectionHeading('گزارش‌ها', subtitle: 'خلاصه‌ای از وضعیت مالی کسب‌وکار'),
    const SizedBox(height: 14),
    _reportCard('فروش / دریافت کل', '${_totalAmount(entries.where((e) => e.income))} تومان', Icons.show_chart, forest),
    _reportCard('هزینه / پرداخت کل', '${_totalAmount(entries.where((e) => !e.income))} تومان', Icons.account_balance_wallet_outlined, const Color(0xFFB27B22)),
    _reportCard('مانده خالص', '${_netAmount(entries)} تومان', Icons.savings_outlined, const Color(0xFF527A9A)),
    const SizedBox(height: 12),
    if (entries.isEmpty)
      const _EmptyState(message: 'هنوز تراکنشی ثبت نکرده‌ای. با ثبت دریافت‌ها و پرداخت‌ها، گزارش‌ها محاسبه می‌شوند.'),
  ]);
  Widget _reportCard(String title, String value, IconData icon, Color color) => Card(
    elevation: 0, color: Colors.white, margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(leading: CircleAvatar(backgroundColor: color.withValues(alpha: .1), child: Icon(icon, color: color)), title: Text(title), subtitle: Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: ink))),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.subtitle, super.key});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
    if (subtitle != null) ...[
      const SizedBox(height: 3),
      Text(subtitle!, style: const TextStyle(fontSize: 11, color: muted)),
    ],
  ]);
}


int _parseAmount(String value) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  var normalized = value;
  for (var i = 0; i < 10; i++) {
    normalized = normalized.replaceAll(persian[i], '$i').replaceAll(arabic[i], '$i');
  }
  return int.tryParse(normalized.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

String _totalAmount(Iterable<BusinessEntry> items) =>
    items.fold<int>(0, (sum, item) => sum + _parseAmount(item.amount)).toString();

String _netAmount(Iterable<BusinessEntry> items) {
  final income = items.where((e) => e.income);
  final expenses = items.where((e) => !e.income);
  final total = income.fold<int>(0, (sum, e) => sum + _parseAmount(e.amount)) -
      expenses.fold<int>(0, (sum, e) => sum + _parseAmount(e.amount));
  return total.toString();
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE8EDE9)),
    ),
    child: Text(message, textAlign: TextAlign.center,
      style: const TextStyle(color: muted, height: 1.6)),
  );
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.entry});
  final BusinessEntry entry;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE9EEEA))),
    child: Row(children: [
      CircleAvatar(backgroundColor: entry.income ? mint : const Color(0xFFFFF1E9), child: Icon(entry.income ? Icons.south_west_rounded : Icons.north_east_rounded, color: entry.income ? forest : const Color(0xFFB76537))),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(entry.date, style: const TextStyle(fontSize: 10, color: muted)),
      ])),
      Text('${entry.income ? '+' : '-'} ${entry.amount}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: entry.income ? forest : const Color(0xFFB76537))),
    ]),
  );
}

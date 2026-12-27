
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  runApp(const AttendraApp());
}

const navy = Color(0xFF101B2D);
const gold = Color(0xFFD6AD65);
const green = Color(0xFF229B73);

class AttendraApp extends StatelessWidget {
  const AttendraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ATTENDRA',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;
  DateTime month = DateTime.now();
  Set<String> attendance = {};
  String employee = 'Pengguna ATTENDRA';
  double salary = 113000;
  bool darkMode = false;

  final titles = [
    'Dashboard',
    'Kalender',
    'Statistik',
    'Pengaturan'
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  String key(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      attendance = prefs.getStringList('attendance')?.toSet() ?? {};
      employee = prefs.getString('employee') ?? employee;
      salary = prefs.getDouble('salary') ?? salary;
      darkMode = prefs.getBool('dark') ?? false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('attendance', attendance.toList());
    await prefs.setString('employee', employee);
    await prefs.setDouble('salary', salary);
    await prefs.setBool('dark', darkMode);
  }

  void toggle(DateTime date) {
    setState(() {
      final k = key(date);
      if (attendance.contains(k)) {
        attendance.remove(k);
      } else {
        attendance.add(k);
      }
    });
    saveData();
  }

  int get monthCount {
    return attendance.where((e) {
      final d = DateTime.parse(e);
      return d.year == month.year && d.month == month.month;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: darkMode ? Brightness.dark : Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          brightness: darkMode ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor:
            darkMode ? const Color(0xFF101B2D) : const Color(0xFFF5F6F9),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              header(),
              Expanded(child: content()),
              navigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.all(22),
      color: navy,
      child: Row(
        children: [
          const Icon(Icons.calendar_month, color: gold, size: 32),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ATTENDRA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    )),
                Text('PERSONAL WORK ATTENDANCE',
                    style: TextStyle(color: gold, fontSize: 9)),
              ],
            ),
          ),
          Icon(Icons.account_circle, color: Colors.white70, size: 30),
        ],
      ),
    );
  }

  Widget content() {
    if (page == 0) return dashboard();
    if (page == 1) return calendarPage();
    if (page == 2) return statistics();
    return settings();
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Selamat datang,',
            style: TextStyle(color: Colors.grey.shade600)),
        Text(employee,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('KEHADIRAN BULAN INI',
                  style: TextStyle(color: gold, letterSpacing: 1)),
              const SizedBox(height: 12),
              Text('$monthCount Hari',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold)),
              const Text('Total hari kerja yang tercatat',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: statCard('Total catatan', '${attendance.length}', Icons.event_available)),
            const SizedBox(width: 12),
            Expanded(child: statCard('Estimasi upah', NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(monthCount * salary), Icons.wallet)),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Akses cepat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => setState(() => page = 1),
          icon: const Icon(Icons.calendar_month),
          label: const Text('Buka Kalender Kehadiran'),
          style: FilledButton.styleFrom(
            backgroundColor: navy,
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget calendarPage() {
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(DateFormat('MMMM yyyy', 'id_ID').format(month),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            IconButton(
              onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
              .map((e) => Expanded(
                    child: Center(
                      child: Text(e,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: offset + days,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            if (index < offset) return const SizedBox();
            final day = index - offset + 1;
            final date = DateTime(month.year, month.month, day);
            final present = attendance.contains(key(date));

            return GestureDetector(
              onTap: () => toggle(date),
              child: Container(
                decoration: BoxDecoration(
                  color: present ? green : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: present ? green : Colors.grey.withAlpha(50),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$day',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: present ? Colors.white : null,
                        )),
                    if (present)
                      const Icon(Icons.check, size: 13, color: Colors.white),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Text('Total hadir: $monthCount hari',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Ketuk tanggal untuk menandai hadir. Ketuk kembali untuk membatalkan.'),
      ],
    );
  }

  Widget statistics() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Statistik Kehadiran',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        statCard('Total seluruh kehadiran', '${attendance.length} hari', Icons.event_available),
        const SizedBox(height: 12),
        statCard('Kehadiran bulan ini', '$monthCount hari', Icons.calendar_month),
        const SizedBox(height: 12),
        statCard('Estimasi upah bulan ini',
            NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(monthCount * salary),
            Icons.payments),
      ],
    );
  }

  Widget settings() {
    final nameController = TextEditingController(text: employee);
    final salaryController = TextEditingController(text: salary.toStringAsFixed(0));

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Pengaturan',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Nama pengguna',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) {
            employee = v;
            saveData();
            setState(() {});
          },
        ),
        const SizedBox(height: 15),
        TextField(
          controller: salaryController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Upah per hari (Rp)',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) {
            salary = double.tryParse(v) ?? salary;
            saveData();
            setState(() {});
          },
        ),
        const SizedBox(height: 15),
        SwitchListTile(
          title: const Text('Mode gelap'),
          value: darkMode,
          onChanged: (v) {
            setState(() => darkMode = v);
            saveData();
          },
        ),
        const SizedBox(height: 15),
        FilledButton(
          onPressed: () {
            employee = nameController.text;
            salary = double.tryParse(salaryController.text) ?? salary;
            saveData();
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Pengaturan disimpan')),
            );
          },
          child: const Text('Simpan pengaturan'),
        ),
      ],
    );
  }

  Widget navigation() {
    return NavigationBar(
      selectedIndex: page,
      onDestinationSelected: (v) => setState(() => page = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Kalender'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Statistik'),
        NavigationDestination(icon: Icon(Icons.settings), label: 'Pengaturan'),
      ],
    );
  }
}

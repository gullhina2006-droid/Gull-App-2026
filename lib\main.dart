import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:intl/intl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GullApp());
}

class GullApp extends StatefulWidget {
  const GullApp({super.key});
  @override
  State<GullApp> createState() => _GullAppState();
}

class _GullAppState extends State<GullApp> {
  bool urdu = false;
  void toggleLanguage() => setState(() => urdu = !urdu);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gull',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3157a4)),
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: AuthGate(urdu: urdu, onToggleLanguage: toggleLanguage),
    );
  }
}

String tr(bool urdu, String en, String ur) => urdu ? ur : en;

class AuthGate extends StatelessWidget {
  final bool urdu;
  final VoidCallback onToggleLanguage;
  const AuthGate({super.key, required this.urdu, required this.onToggleLanguage});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) {
          return LoginPage(urdu: urdu, onToggleLanguage: onToggleLanguage);
        }
        return HomePage(urdu: urdu, onToggleLanguage: onToggleLanguage);
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  final bool urdu;
  final VoidCallback onToggleLanguage;
  const LoginPage({super.key, required this.urdu, required this.onToggleLanguage});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool createAccount = false;
  bool phoneMode = false;
  bool busy = false;
  String? verificationId;

  Future<void> runEmailAuth() async {
    setState(() => busy = true);
    try {
      if (createAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(), password: password.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(), password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? e.code);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> sendOtp() async {
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone.text.trim(),
        verificationCompleted: (credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
        },
        verificationFailed: (e) => showMessage(e.message ?? e.code),
        codeSent: (id, _) {
          if (mounted) setState(() => verificationId = id);
          showMessage(tr(widget.urdu, 'Verification code sent.', 'تصدیقی کوڈ بھیج دیا گیا ہے۔'));
        },
        codeAutoRetrievalTimeout: (id) => verificationId = id,
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? e.code);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> verifyOtp() async {
    if (verificationId == null) return;
    setState(() => busy = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!, smsCode: otp.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? e.code);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ur = widget.urdu;
    return Scaffold(
      appBar: AppBar(actions: [
        TextButton(onPressed: widget.onToggleLanguage,
          child: Text(ur ? 'English' : 'اردو')),
      ]),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Image.asset('assets/gull_logo.png', width: 92, height: 92),
              const SizedBox(height: 8),
              const Text('Gull', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              Text(tr(ur, 'Your personal lecture assistant', 'آپ کا ذاتی لیکچر اسسٹنٹ'),
                textAlign: TextAlign.center),
              const SizedBox(height: 28),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(tr(ur, 'Email', 'ای میل'))),
                  ButtonSegment(value: true, label: Text(tr(ur, 'Phone', 'فون'))),
                ],
                selected: {phoneMode},
                onSelectionChanged: (s) => setState(() => phoneMode = s.first),
              ),
              const SizedBox(height: 16),
              if (!phoneMode) ...[
                TextField(controller: email, keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: tr(ur, 'Email address', 'ای میل ایڈریس'))),
                const SizedBox(height: 12),
                TextField(controller: password, obscureText: true,
                  decoration: InputDecoration(labelText: tr(ur, 'Password (at least 6 characters)', 'پاس ورڈ (کم از کم 6 حروف)'))),
                const SizedBox(height: 16),
                FilledButton(onPressed: busy ? null : runEmailAuth,
                  child: Text(busy ? '...' : tr(ur, createAccount ? 'Create account' : 'Log in',
                    createAccount ? 'اکاؤنٹ بنائیں' : 'لاگ اِن کریں'))),
                TextButton(onPressed: () => setState(() => createAccount = !createAccount),
                  child: Text(tr(ur, createAccount ? 'Already have an account? Log in' : 'New student? Create account',
                    createAccount ? 'اکاؤنٹ ہے؟ لاگ اِن کریں' : 'نئے طالب علم؟ اکاؤنٹ بنائیں'))),
              ] else ...[
                TextField(controller: phone, keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: tr(ur, 'Phone with country code, e.g. +92...', 'ملکی کوڈ کے ساتھ فون نمبر، مثلاً +92...'))),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: busy ? null : sendOtp,
                  child: Text(tr(ur, 'Send verification code', 'تصدیقی کوڈ بھیجیں'))),
                if (verificationId != null) ...[
                  TextField(controller: otp, keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: tr(ur, 'SMS code', 'ایس ایم ایس کوڈ'))),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: busy ? null : verifyOtp,
                    child: Text(tr(ur, 'Verify and log in', 'تصدیق کرکے لاگ اِن کریں'))),
                ],
              ],
              const SizedBox(height: 12),
              Text(tr(ur, 'By continuing, you agree to use your own account and keep your timetable private.',
                'جاری رکھنے سے آپ اپنے اکاؤنٹ کے استعمال اور ٹائم ٹیبل کی رازداری سے اتفاق کرتے ہیں۔'),
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}

class ClassEntry {
  final String id, subject, room, teacher, day;
  final int startMinutes, endMinutes;
  ClassEntry({required this.id, required this.subject, required this.room,
    required this.teacher, required this.day, required this.startMinutes, required this.endMinutes});

  factory ClassEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ClassEntry(id: doc.id, subject: d['subject'] ?? '', room: d['room'] ?? '',
      teacher: d['teacher'] ?? '', day: d['day'] ?? 'Monday',
      startMinutes: d['startMinutes'] ?? 540, endMinutes: d['endMinutes'] ?? 600);
  }
  Map<String, dynamic> toMap() => {
    'subject': subject, 'room': room, 'teacher': teacher, 'day': day,
    'startMinutes': startMinutes, 'endMinutes': endMinutes,
  };
}

class HomePage extends StatefulWidget {
  final bool urdu;
  final VoidCallback onToggleLanguage;
  const HomePage({super.key, required this.urdu, required this.onToggleLanguage});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool admin = false;
  bool checkingRole = true;
  int tab = 0;
  final db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    checkAdmin();
  }

  Future<void> checkAdmin() async {
    try {
      final token = await FirebaseAuth.instance.currentUser!.getIdTokenResult(true);
      admin = token.claims?['admin'] == true;
    } catch (_) { admin = false; }
    if (mounted) setState(() => checkingRole = false);
  }

  CollectionReference<Map<String, dynamic>> get myClasses =>
      db.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).collection('classes');

  Stream<QuerySnapshot<Map<String, dynamic>>> get classStream =>
      myClasses.orderBy('day').orderBy('startMinutes').snapshots();

  @override
  Widget build(BuildContext context) {
    final ur = widget.urdu;
    final pages = [
      dashboard(ur),
      timetable(ur),
      if (admin) adminPage(ur),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gull', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(onPressed: widget.onToggleLanguage,
            child: Text(ur ? 'English' : 'اردو')),
          IconButton(tooltip: tr(ur, 'Log out', 'لاگ آؤٹ'),
            onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: checkingRole ? const Center(child: CircularProgressIndicator()) : pages[tab],
      floatingActionButton: tab == 1 ? FloatingActionButton.extended(
        onPressed: addClass, icon: const Icon(Icons.add),
        label: Text(tr(ur, 'Add class', 'کلاس شامل کریں'))) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined),
            label: tr(ur, 'Home', 'ہوم')),
          NavigationDestination(icon: const Icon(Icons.calendar_month),
            label: tr(ur, 'Timetable', 'ٹائم ٹیبل')),
          if (admin) NavigationDestination(icon: const Icon(Icons.admin_panel_settings),
            label: tr(ur, 'Admin', 'ایڈمن')),
        ],
      ),
    );
  }

  Widget dashboard(bool ur) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: classStream,
      builder: (context, snap) {
        final entries = snap.data?.docs.map(ClassEntry.fromDoc).toList() ?? [];
        final now = DateTime.now();
        final today = DateFormat('EEEE').format(now);
        final mins = now.hour * 60 + now.minute;
        final todays = entries.where((e) => e.day == today).toList()
          ..sort((a,b) => a.startMinutes.compareTo(b.startMinutes));
        ClassEntry? next;
        for (final c in todays) {
          if (c.startMinutes > mins) { next = c; break; }
        }
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text(DateFormat('EEEE, d MMMM yyyy').format(now),
            style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 18),
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(ur, 'NEXT LECTURE', 'اگلا لیکچر'),
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 12),
              if (snap.connectionState == ConnectionState.waiting)
                const CircularProgressIndicator()
              else if (next == null)
                Text(tr(ur, 'No more lectures scheduled today.', 'آج مزید کوئی لیکچر شیڈول نہیں ہے۔'))
              else ...[
                Text(next.subject, style: Theme.of(context).textTheme.headlineSmall),
                Text('${clock(next.startMinutes)} – ${clock(next.endMinutes)}'),
                Text('${tr(ur, 'Room', 'کمرہ')}: ${next.room}'),
                if (next.teacher.isNotEmpty) Text('${tr(ur, 'Teacher', 'استاد')}: ${next.teacher}'),
              ],
            ],
          ))),
          const SizedBox(height: 18),
          Text(tr(ur, "TODAY'S CLASSES", 'آج کی کلاسز'),
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (todays.isEmpty) Text(tr(ur, 'Add your classes in Timetable.', 'ٹائم ٹیبل میں اپنی کلاسز شامل کریں۔')),
          ...todays.map((c) => Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.menu_book)),
            title: Text(c.subject),
            subtitle: Text('${clock(c.startMinutes)} – ${clock(c.endMinutes)}  •  ${c.room}'),
          ))),
          const SizedBox(height: 18),
          Text(tr(ur, 'SPECIAL DAYS', 'خاص دن'),
            style: Theme.of(context).textTheme.titleLarge),
          const Card(child: ListTile(
            leading: Icon(Icons.event_available),
            title: Text('Special days and holidays'),
            subtitle: Text('Official dates will appear here when the admin publishes them.'),
          )),
        ]);
      },
    );
  }

  Widget timetable(bool ur) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: classStream,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final entries = snap.data!.docs.map(ClassEntry.fromDoc).toList();
        if (entries.isEmpty) return Center(child: Text(tr(ur,
          'No classes yet. Tap Add class to create your timetable.',
          'ابھی کوئی کلاس نہیں۔ ٹائم ٹیبل بنانے کے لیے Add class دبائیں۔')));
        return ListView(padding: const EdgeInsets.all(12), children: [
          for (final day in ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'])
            if (entries.any((e) => e.day == day)) ...[
              Padding(padding: const EdgeInsets.fromLTRB(8,12,8,4),
                child: Text(day, style: Theme.of(context).textTheme.titleMedium)),
              ...entries.where((e) => e.day == day).map((c) => Card(child: ListTile(
                title: Text(c.subject),
                subtitle: Text('${clock(c.startMinutes)}–${clock(c.endMinutes)}  •  ${c.room}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) => v == 'edit' ? addClass(existing: c) : deleteClass(c),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(tr(ur,'Edit','ترمیم'))),
                    PopupMenuItem(value: 'delete', child: Text(tr(ur,'Delete','حذف'))),
                  ],
                ),
              ))),
            ],
        ]);
      },
    );
  }

  Widget adminPage(bool ur) {
    final announcement = TextEditingController();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr(ur, 'Admin announcements', 'ایڈمن اعلانات'),
        style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      TextField(controller: announcement, maxLines: 3,
        decoration: InputDecoration(labelText: tr(ur, 'Write an announcement', 'اعلان لکھیں'))),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: () async {
          final value = announcement.text.trim();
          if (value.isEmpty) return;
          await db.collection('announcements').add({
            'message': value, 'createdAt': FieldValue.serverTimestamp(),
            'createdBy': FirebaseAuth.instance.currentUser!.uid,
          });
          announcement.clear();
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(ur, 'Announcement published.', 'اعلان شائع ہوگیا۔'))));
        },
        icon: const Icon(Icons.campaign),
        label: Text(tr(ur, 'Publish', 'شائع کریں')),
      ),
      const SizedBox(height: 20),
      Text(tr(ur, 'Published announcements', 'شائع شدہ اعلانات'),
        style: Theme.of(context).textTheme.titleMedium),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('announcements').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const LinearProgressIndicator();
          return Column(children: snap.data!.docs.map((d) => Card(
            child: ListTile(title: Text(d.data()['message'] ?? '')),
          )).toList());
        },
      ),
      const SizedBox(height: 16),
      Text(tr(ur, 'Admin access is controlled by a server-side Firebase custom claim.',
        'ایڈمن رسائی Firebase کے محفوظ server-side custom claim سے کنٹرول ہوتی ہے۔'),
        style: Theme.of(context).textTheme.bodySmall),
    ]);
  }

  Future<void> addClass({ClassEntry? existing}) async {
    final subject = TextEditingController(text: existing?.subject ?? '');
    final room = TextEditingController(text: existing?.room ?? '');
    final teacher = TextEditingController(text: existing?.teacher ?? '');
    String day = existing?.day ?? 'Monday';
    TimeOfDay start = timeFrom(existing?.startMinutes ?? 540);
    TimeOfDay end = timeFrom(existing?.endMinutes ?? 600);
    final result = await showDialog<bool>(context: context, builder: (dialogContext) =>
      StatefulBuilder(builder: (context, setDialog) => AlertDialog(
        title: Text(existing == null ? 'Add class' : 'Edit class'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: subject, decoration: const InputDecoration(labelText: 'Subject')),
          const SizedBox(height: 8),
          TextField(controller: room, decoration: const InputDecoration(labelText: 'Room')),
          const SizedBox(height: 8),
          TextField(controller: teacher, decoration: const InputDecoration(labelText: 'Teacher (optional)')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: day, decoration: const InputDecoration(labelText: 'Day'),
            items: ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday']
              .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => day = v); },
          ),
          ListTile(title: const Text('Start time'), subtitle: Text(start.format(context)),
            onTap: () async { final t = await showTimePicker(context: context, initialTime: start); if (t != null) setDialog(() => start = t); }),
          ListTile(title: const Text('End time'), subtitle: Text(end.format(context)),
            onTap: () async { final t = await showTimePicker(context: context, initialTime: end); if (t != null) setDialog(() => end = t); }),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
        ],
      )));
    if (result != true) return;
    if (subject.text.trim().isEmpty || toMinutes(end) <= toMinutes(start)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a subject and a valid end time.')));
      return;
    }
    final item = ClassEntry(id: existing?.id ?? '', subject: subject.text.trim(),
      room: room.text.trim(), teacher: teacher.text.trim(), day: day,
      startMinutes: toMinutes(start), endMinutes: toMinutes(end));
    if (existing == null) {
      await myClasses.add(item.toMap());
    } else {
      await myClasses.doc(existing.id).update(item.toMap());
    }
  }

  Future<void> deleteClass(ClassEntry c) async => myClasses.doc(c.id).delete();
}

int toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
TimeOfDay timeFrom(int value) => TimeOfDay(hour: value ~/ 60, minute: value % 60);
String clock(int value) => DateFormat('h:mm a').format(
  DateTime(2020, 1, 1, value ~/ 60, value % 60));

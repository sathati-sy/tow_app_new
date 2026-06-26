import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseMessaging.instance.requestPermission();

try {
  String? token = await FirebaseMessaging.instance.getToken();
  print('FCM TOKEN: $token');
} catch (e) {
  print('FCM token skipped: $e');
}

  runApp(const TowApp());
}

List<Map<String, String>> orders = [];

class TowApp extends StatelessWidget {
  const TowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<Widget> checkUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LanguageScreen();
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final userType = doc.data()?['userType'];

    if (userType == 'driver') {
      return const DriverScreen();
    }

    return const CustomerHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: checkUser(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return snapshot.data!;
      },
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: const Text('اختر اللغة'),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.language, size: 100, color: Colors.amber),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                MaterialPageRoute(
  builder: (_) => const RoleScreen(language: 'ar'),
),
                );
              },
              child: const Text('العربية'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
  onPressed: () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const RoleScreen(language: 'en'),
      ),
    );
  },
  child: const Text('English'),
),
          ],
        ),
      ),
    );
  }
}
class RoleScreen extends StatelessWidget {
  final String language;

  const RoleScreen({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: Text(language == 'en' ? 'Sathati' : 'سطحتي'),
        centerTitle: true,
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_shipping, size: 120, color: Colors.amber),
            const SizedBox(height: 20),
             Text(
  language == 'en' ? 'Choose account type' : 'اختر نوع الحساب',
  style: const TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
  ),
),
const SizedBox(height: 40),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
              ),
              onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PhoneLoginScreen(
        userType: 'customer',
        language: language,
      ),
    ),
  );
},
              icon: const Icon(Icons.person),
              label: Text(
  language == 'en' ? 'Customer' : 'أنا عميل',
  style: const TextStyle(fontSize: 20),
),
),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
  backgroundColor: Colors.black87,
  foregroundColor: Colors.white,
  minimumSize: const Size(double.infinity, 60),
),
onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>  PhoneLoginScreen(userType: 'driver', language: language),
    ),
  );
      },
      icon: const Icon(Icons.engineering),
      label: Text(
        language == 'en' ? 'Driver' : 'أنا سائق',
        style: const TextStyle(fontSize: 20),
      ),
    ),
          ],
        ),
      ),
    );
  }
}

class PhoneLoginScreen extends StatefulWidget {
  final String userType;
  final String language;

  const PhoneLoginScreen({
    super.key,
    required this.userType,
    required this.language,
  });

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
    title: Text(
      widget.language == 'en'
          ? (widget.userType == 'driver' ? 'Driver Login' : 'Customer Login')
          : (widget.userType == 'driver'
              ? 'تسجيل دخول السائق'
              : 'تسجيل دخول العميل'),
    ),
    backgroundColor: Colors.amber,
  ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
  labelText: widget.language == 'en' ? 'Phone Number' : 'رقم الهاتف',
                border: OutlineInputBorder(),
                hintText: '+31643713924',
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
  onPressed: () async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'en'
                ? 'Please enter phone number'
                : 'اكتبي رقم الهاتف',
          ),
        ),
      );
      return;
    }

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) {},
      verificationFailed: (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Error')),
        );
      },
      codeSent: (verificationId, resendToken) {
        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(
  verificationId: verificationId,
  userType: widget.userType,
  language: widget.language,
),
          ),
        );
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.amber,
    minimumSize: const Size(double.infinity, 55),
  ),
  child: Text(
    widget.language == 'en'
        ? 'Send SMS Code'
        : 'إرسال رمز التحقق',
  ),
),
          ],
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final String verificationId;
final String userType;
final String language;

  const OtpScreen({
    super.key,
    required this.verificationId,
    required this.userType,
    required this.language,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final codeController = TextEditingController();

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> verifyCode() async {
  final credential = PhoneAuthProvider.credential(
    verificationId: widget.verificationId,
    smsCode: codeController.text.trim(),
  );

  final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

  final user = userCredential.user;

  if (user != null) {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'phone': user.phoneNumber,
      'userType': widget.userType,
      'createdAt': Timestamp.now(),
    });
  }

  if (!mounted) return;

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => widget.userType == 'driver'
          ? DriverScreen(language: widget.language)
          : CustomerHomeScreen(language: widget.language),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.language == 'en' ? 'Verification Code' : 'رمز التحقق'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              decoration:  InputDecoration(
                labelText: widget.language == 'en'
    ? 'Enter verification code'
    : 'ادخلي رمز التحقق',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: verifyCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                minimumSize: const Size(double.infinity, 55),
              ),
              child: Text(widget.language == 'en' ? 'Confirm' : 'تأكيد'),
            ),
          ],
        ),
      ),
    );
  }
}

 class CustomerHomeScreen extends StatelessWidget {
  final String language;

  const CustomerHomeScreen({super.key, this.language = 'ar'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: Text(language == 'en' ? 'Customer' : 'العميل'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 35),
            const Icon(Icons.car_crash, size: 110, color: Colors.amber),
            const SizedBox(height: 15),
            Text(
              language == 'en' ? 'Request a tow truck now' : 'اطلب سطحة الآن',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 35),
            ServiceCard(icon: Icons.local_shipping, title: language == 'en' ? 'Car towing' : 'سحب سيارة'),
            ServiceCard(icon: Icons.build, title: language == 'en' ? 'Roadside assistance' : 'مساعدة على الطريق'),
            ServiceCard(icon: Icons.location_on, title: language == 'en' ? 'Automatic location' : 'تحديد موقع تلقائي'),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
              ),
              onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => OrderScreen(language: language),
    ),
  );
},
              child: Text(
                language == 'en' ? 'Start Order' : 'بدء الطلب',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const ServiceCard({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: Icon(icon, color: Colors.amber),
        title: Text(title, style: const TextStyle(fontSize: 17)),
      ),
    );
  }
}

class OrderScreen extends StatefulWidget {
  final String language;

  const OrderScreen({super.key, this.language = 'ar'});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final carController = TextEditingController();
  final plateController = TextEditingController();
  final notesController = TextEditingController();

  String locationText = '';

  @override
  void initState() {
    super.initState();
    locationText = widget.language == 'en'
        ? 'Location not selected yet'
        : 'لم يتم تحديد الموقع بعد';
  }

  String lat = '';
  String lng = '';

  Future<void> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() => locationText =
          widget.language == 'en' ? 'Location service is off' : 'خدمة الموقع مغلقة');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => locationText =
          widget.language == 'en' ? 'Location permission denied' : 'لم يتم السماح بالموقع');
      return;
    }

    Position position = await Geolocator.getCurrentPosition();

    if (!mounted) return;

    setState(() {
      lat = position.latitude.toString();
      lng = position.longitude.toString();
      locationText = 'Lat: $lat, Lng: $lng';
    });
  }

  Future<void> sendOrder() async {
    await FirebaseFirestore.instance.collection('orders').add({
      'name': nameController.text,
      'phone': phoneController.text,
      'car': carController.text,
      'plate': plateController.text,
      'notes': notesController.text,
      'location': locationText,
      'lat': lat,
      'lng': lng,
      'status': 'new',
      'createdAt': Timestamp.now(),
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.language == 'en' ? '✅ Order sent' : '✅ تم إرسال الطلب'),
        content: Text(widget.language == 'en'
            ? 'The driver will see the order now'
            : 'السائق سيشاهد الطلب الآن'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(widget.language == 'en' ? 'OK' : 'حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: Text(widget.language == 'en' ? 'Tow Request' : 'طلب سطحة'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Icon(Icons.local_shipping, size: 85, color: Colors.amber),
            const SizedBox(height: 20),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: widget.language == 'en' ? 'Customer name' : 'اسم العميل',
                prefixIcon: const Icon(Icons.person),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: widget.language == 'en' ? 'Phone number' : 'رقم الجوال',
                prefixIcon: const Icon(Icons.phone),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: carController,
              decoration: InputDecoration(
                labelText: widget.language == 'en' ? 'Car type' : 'نوع السيارة',
                prefixIcon: const Icon(Icons.directions_car),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

TextField(
  controller: plateController,
  decoration: InputDecoration(
    labelText: widget.language == 'en' ? 'Plate number' : 'رقم لوحة السيارة',
    prefixIcon: const Icon(Icons.confirmation_number),
    border: const OutlineInputBorder(),
  ),
),
const SizedBox(height: 15),

            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: widget.language == 'en' ? 'Notes' : 'ملاحظات',
                prefixIcon: const Icon(Icons.note),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.white,
              ),
              onPressed: getLocation,
              icon: const Icon(Icons.location_on),
              label: Text(widget.language == 'en' ? 'Get my location' : 'تحديد موقعي'),
            ),

            const SizedBox(height: 10),
            Text(locationText, textAlign: TextAlign.center),
            const SizedBox(height: 25),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
              ),
              onPressed: sendOrder,
              child: Text(
                widget.language == 'en' ? 'Send Order' : 'إرسال الطلب',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DriverScreen extends StatefulWidget {
  final String language;

  const DriverScreen({super.key, this.language = 'ar'});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  Future<void> openMap(String lat, String lng) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void callCustomer(String phone) async {
    final Uri url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> changeStatus(String id, String status) async {
    await FirebaseFirestore.instance.collection('orders').doc(id).update({
      'status': status,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.language == 'en';

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: Text(isEn ? 'Driver Orders' : 'طلبات السائق'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(child: Text(isEn ? 'No orders yet' : 'لا يوجد طلبات حالياً'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final order = doc.data() as Map<String, dynamic>;

              final lat = order['lat'] ?? '';
              final lng = order['lng'] ?? '';
              final phone = order['phone'] ?? '';

              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${isEn ? 'Customer' : 'العميل'}: ${order['name']}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('${isEn ? 'Phone' : 'الجوال'}: $phone'),
                      Text('${isEn ? 'Car' : 'السيارة'}: ${order['car']}'),
                      Text(
  '${isEn ? 'Plate' : 'رقم اللوحة'}: ${order['plate'] ?? ''}',
),
                      Text('${isEn ? 'Notes' : 'ملاحظات'}: ${order['notes']}'),
                      Text('${isEn ? 'Status' : 'الحالة'}: ${order['status']}',
                          style: const TextStyle(color: Colors.green)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.map, color: Colors.green),
                            onPressed: lat.isEmpty ? null : () => openMap(lat, lng),
                          ),
                          IconButton(
                            icon: const Icon(Icons.phone, color: Colors.blue),
                            onPressed: phone.isEmpty ? null : () => callCustomer(phone),
                          ),
                          ElevatedButton(
                            onPressed: () => changeStatus(
                              doc.id,
                              isEn ? 'Accepted' : 'تم قبول الطلب',
                            ),
                            child: Text(isEn ? 'Accept' : 'قبول'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => changeStatus(
                              doc.id,
                              isEn ? 'Completed' : 'تم إنهاء الطلب',
                            ),
                            child: Text(isEn ? 'Finish' : 'إنهاء'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
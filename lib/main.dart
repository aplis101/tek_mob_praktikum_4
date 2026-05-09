import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const SmartPrayerApp());
}

class SmartPrayerApp extends StatelessWidget {
  const SmartPrayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum 4 - API & Navigasi',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomePage(),
    );
  }
}

// ==========================================
// الصفحة الأولى: إدخال البيانات والتحقق منها
// ==========================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 1. مفتاح للتحكم في النموذج (Form)
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Jadwal Shalat', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey, // ربط النموذج بالمفتاح
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mosque, size: 80, color: Colors.teal),
              const SizedBox(height: 20),
              const Text(
                'Masukkan Nama Kota Anda',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              // 2. حقل الإدخال مع نظام التحقق (Validation)
              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(
                  labelText: 'Contoh: Yogyakarta, Makkah, Jakarta',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama kota tidak boleh kosong!'; // رسالة الخطأ
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              // 3. الزر الأول (ElevatedButton) للتنقل
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    // التحقق من صحة البيانات قبل الانتقال
                    if (_formKey.currentState!.validate()) {
                      // 4. الانتقال للصفحة الثانية (Navigator.push) مع تمرير اسم المدينة
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PrayerTimesPage(city: _cityController.text),
                        ),
                      );
                    }
                  },
                  child: const Text('Cari Jadwal', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// الصفحة الثانية: جلب البيانات من API وعرضها
// ==========================================
class PrayerTimesPage extends StatelessWidget {
  final String city;
  const PrayerTimesPage({super.key, required this.city});

  // دالة لجلب البيانات من Aladhan API
  Future<Map<String, dynamic>> fetchPrayerTimes() async {
    final url = Uri.parse('https://api.aladhan.com/v1/timingsByAddress?address=$city');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body)['data']['timings'];
    } else {
      throw Exception('Gagal mengambil data dari API');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal Shalat: $city', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
      ),
      // 5. استخدام FutureBuilder لمراقبة حالة الاتصال بالإنترنت
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchPrayerTimes(),
        builder: (context, snapshot) {
          // حالة الانتظار (Loading)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          // حالة الخطأ (Error)
          else if (snapshot.hasError) {
            return Center(child: Text('Terjadi Kesalahan: ${snapshot.error}'));
          } 
          // حالة النجاح وعرض البيانات
          else if (snapshot.hasData) {
            // تحويل البيانات (Map) إلى قائمة (List) لسهولة العرض
            final timings = snapshot.data!.entries.toList();

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: timings.length,
                    itemBuilder: (context, index) {
                      final prayer = timings[index];
                      
                      // 6. استخدام GestureDetector للتفاعل عند النقر
                      return GestureDetector(
                        onTap: () {
                          // إظهار رسالة منبثقة عند النقر على وقت الصلاة
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Waktu ${prayer.key} adalah pukul ${prayer.value}'),
                              backgroundColor: Colors.teal.shade700,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.access_time, color: Colors.teal),
                            title: Text(prayer.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                            trailing: Text(prayer.value, style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // 7. الزر الثاني (TextButton) للعودة (Navigator.pop)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.teal),
                    label: const Text('Kembali ke Pencarian', style: TextStyle(color: Colors.teal, fontSize: 16)),
                  ),
                )
              ],
            );
          } else {
            return const Center(child: Text('Tidak ada data tersedia.'));
          }
        },
      ),
    );
  }
}
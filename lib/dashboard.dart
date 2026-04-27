import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_muhammadhasif/academic_integrity.dart';
import 'login.dart';
import 'logs.dart';
import 'notification_service.dart';

class IoTDashboardApp extends StatefulWidget {
  const IoTDashboardApp({super.key});

  @override
  State<IoTDashboardApp> createState() => _IoTDashboardAppState();
}

class _IoTDashboardAppState extends State<IoTDashboardApp> {
  final DatabaseReference _myRTDB = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://automated-room-controller-default-rtdb.asia-southeast1.firebasedatabase.app",
  ).ref();

  bool ledSwitch = false;
  bool relaySwitch = false;

  double temperature = 0.0;
  double humidity = 0.0;
  int gas = 0;
  int light = 0;
  String systemStatus = "SAFE";
  String lastUpdated = 'Waiting for live data...';

  @override
  void initState() {
    super.initState();
    readDatabaseUpdates();
  }

  void _logToFirestore() {
    FirebaseFirestore.instance.collection('sensor_logs').add({
      'temp': temperature,
      'hum': humidity,
      'gas': gas,
      'light': light,
      'status': systemStatus,
      'timestamp': FieldValue.serverTimestamp(),
    }).catchError((e) => print("Firestore Log Error: $e"));
  }

  void _markDataUpdated() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    lastUpdated = '$hour:$minute $period';

    _logToFirestore();
  }

  void readDatabaseUpdates() {
    _myRTDB.child('Status/LED_Realtime').onValue.listen((event) {
      if (mounted) setState(() => ledSwitch = event.snapshot.value as bool? ?? false);
    });
    _myRTDB.child('Status/Fan_Realtime').onValue.listen((event) {
      if (mounted) setState(() => relaySwitch = event.snapshot.value as bool? ?? false);
    });

    _myRTDB.child('System/StatusText').onValue.listen((event) {
      if (mounted) {
        String newStatus = event.snapshot.value?.toString() ?? "SAFE";
        if (newStatus != systemStatus) {
          setState(() {
            systemStatus = newStatus;
          });

          _logToFirestore();

          if (newStatus == "DANGER") {
            NotificationService.showNotification(
                "🚨 SYSTEM DANGER",
                "Critical conditions detected! Check the dashboard."
            );
          } else if (newStatus == "WARNING") {
            NotificationService.showNotification(
                "⚠️ System Warning",
                "Environmental parameters are reaching unsafe levels."
            );
          }
        }
      }
    });

    _myRTDB.child('Sensors/Temperature').onValue.listen((event) {
      if (mounted) {
        setState(() {
          temperature = (event.snapshot.value as num?)?.toDouble() ?? 0.0;
          _markDataUpdated();
        });
      }
    });
    _myRTDB.child('Sensors/Humidity').onValue.listen((event) {
      if (mounted) setState(() => humidity = (event.snapshot.value as num?)?.toDouble() ?? 0.0);
    });
    _myRTDB.child('Sensors/Gas').onValue.listen((event) {
      if (mounted) setState(() => gas = (event.snapshot.value as num?)?.toInt() ?? 0);
    });
    _myRTDB.child('Sensors/Light').onValue.listen((event) {
      if (mounted) setState(() => light = (event.snapshot.value as num?)?.toInt() ?? 0);
    });
  }

  void updateLedSwitch(bool value) async {
    try {
      await _myRTDB.child('Actuator/LED_Manual').set(value);
      setState(() => ledSwitch = value);
    } catch (e) { _showMessage('Failed to update light'); }
  }

  void updateRelaySwitch(bool value) async {
    try {
      await _myRTDB.child('Actuator/Fan_Manual').set(value);
      setState(() => relaySwitch = value);
    } catch (e) { _showMessage('Failed to update fan'); }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.redAccent));
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    Color bannerColor = systemStatus == "SAFE" ? Color(0xFFE8F5E9) : (systemStatus == "WARNING" ? Color(0xFFFFF3E0) : Color(0xFFFFEBEE));
    Color bannerText = systemStatus == "SAFE" ? Color(0xFF2E7D32) : (systemStatus == "WARNING" ? Color(0xFFE65100) : Color(0xFFC62828));
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(icon: Icon(Icons.logout, color: Colors.black87), onPressed: _logout),
        title: Column(children: [
          Text(
            'Gas Monitoring System',
            style: GoogleFonts.montserrat(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text('Lab Controller',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13)),
        ]),
        centerTitle: true,
        actions: [
          IconButton(
              icon: Icon(Icons.info_outline, color: Colors.black87),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AcademicIntegrityPage()))
          ),

          IconButton(
              icon: Icon(Icons.history_rounded, color: Colors.black87),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => LogsPage()))
          ),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [


            AnimatedContainer(
              duration: Duration(milliseconds: 500), width: double.infinity, padding: EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(color: bannerColor, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(systemStatus == "SAFE" ? Icons.check_circle : Icons.warning, color: bannerText),
                SizedBox(width: 10),
                Text("System is $systemStatus", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: bannerText)),
              ]),
            ),
            SizedBox(height: 25),

            Text("Environmental Sensors", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
            SizedBox(height: 15),


            GridView.count(
              shrinkWrap: true, physics: NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.1,
              children: [


                Container(
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), shape: BoxShape.circle), child: Icon(Icons.thermostat, color: Colors.orange, size: 28)),
                    SizedBox(height: 12),
                    Text('Temp', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
                    Text('${temperature.toStringAsFixed(1)}°C', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ]),
                ),


                Container(
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.15), shape: BoxShape.circle), child: Icon(Icons.water_drop, color: Colors.blue, size: 28)),
                    SizedBox(height: 12),
                    Text('Humidity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
                    Text('${humidity.toStringAsFixed(1)}%', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ]),
                ),


                Container(
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.15), shape: BoxShape.circle), child: Icon(Icons.wb_sunny, color: Colors.amber, size: 28)),
                    SizedBox(height: 12),
                    Text('Light', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
                    Text('$light%', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ]),
                ),


                Container(
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: (gas > 300 ? Colors.red : Colors.purple).withOpacity(0.15),
                            shape: BoxShape.circle
                        ),
                        child: Icon(Icons.cloud, color: gas > 300 ? Colors.red : Colors.purple, size: 28)
                    ),
                    SizedBox(height: 12),
                    Text('Gas', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
                    Text('$gas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ]),
                ),
              ],
            ),
            SizedBox(height: 30),

            Text("Quick Controls", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
            SizedBox(height: 15),


            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => updateLedSwitch(!ledSwitch),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300), height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: ledSwitch ? LinearGradient(colors: [Color(0xFF00E676), Color(0xFF1DE9B6)]) : null,
                      color: ledSwitch ? null : Colors.white,
                      border: ledSwitch ? null : Border.all(color: Colors.grey.shade200, width: 1.5),
                      boxShadow: [BoxShadow(color: ledSwitch ? Color(0xFF1DE9B6).withOpacity(0.4) : Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.lightbulb_rounded, size: 38, color: ledSwitch ? Colors.white : Colors.grey.shade400),
                      SizedBox(height: 8),
                      Text(ledSwitch ? "Main Light ON" : "Main Light", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: ledSwitch ? Colors.white : Colors.grey.shade600)),
                    ]),
                  ),
                ),
              ),

              SizedBox(width: 16),


              Expanded(
                child: GestureDetector(
                  onTap: () => updateRelaySwitch(!relaySwitch),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300), height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: relaySwitch ? LinearGradient(colors: [Color(0xFF00E676), Color(0xFF1DE9B6)]) : null,
                      color: relaySwitch ? null : Colors.white,
                      border: relaySwitch ? null : Border.all(color: Colors.grey.shade200, width: 1.5),
                      boxShadow: [BoxShadow(color: relaySwitch ? Color(0xFF1DE9B6).withOpacity(0.4) : Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.mode_fan_off, size: 38, color: relaySwitch ? Colors.white : Colors.grey.shade400),
                      SizedBox(height: 8),
                      Text(relaySwitch ? "Cooling Fan ON" : "Cooling Fan", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: relaySwitch ? Colors.white : Colors.grey.shade600)),
                    ]),
                  ),
                ),
              ),

            ]),
            SizedBox(height: 25),
            Center(child: Text("Last sync: $lastUpdated", style: TextStyle(color: Colors.grey, fontSize: 12))),
          ]),
        ),
      ),
    );
  }
}
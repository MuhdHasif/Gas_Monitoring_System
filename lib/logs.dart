import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class LogsPage extends StatefulWidget {
  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(
          "System Analytics",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Color(0xFF205CEF),
          unselectedLabelColor: Colors.grey,
          indicatorColor: Color(0xFF6F8EF1),
          tabs: [
            Tab(text: "Trends"),
            Tab(text: "Alert History"),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('sensor_logs')
            .orderBy('timestamp', descending: true)
            .limit(15)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error loading data"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;


          List<FlSpot> tempSpots = [];
          List<FlSpot> humSpots = [];
          List<FlSpot> gasSpots = [];
          List<FlSpot> lightSpots = [];


          var reversedDocs = docs.reversed.toList();
          for (int i = 0; i < reversedDocs.length; i++) {
            double t = (reversedDocs[i]['temp'] as num).toDouble();
            double h = (reversedDocs[i]['hum'] as num).toDouble();
            int gas = (reversedDocs[i]['gas'] as num).toInt();
            int light = (reversedDocs[i]['light'] as num).toInt();
            tempSpots.add(FlSpot(i.toDouble(), t));
            humSpots.add(FlSpot(i.toDouble(), h));
            gasSpots.add(FlSpot(i.toDouble(), gas.toDouble()));
            lightSpots.add(FlSpot(i.toDouble(), light.toDouble()));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildChartCard("Temperature (°C)", tempSpots, Colors.orange),
                    SizedBox(height: 25),
                    _buildChartCard("Humidity (%)", humSpots, Colors.blue),
                    SizedBox(height: 25),
                    _buildChartCard("Parts per million (ppm)", gasSpots, Colors.green),
                    SizedBox(height: 25),
                    _buildChartCard("luminance (nits)", gasSpots, Colors.purple),
                  ],
                ),
              ),
              _buildHistoryList(docs),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChartCard(String title, List<FlSpot> spots, Color color) {
    return Container(
      height: 320,
      padding: EdgeInsets.fromLTRB(10, 20, 25, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 15, bottom: 10),
            child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
          ),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1),
                  getDrawingVerticalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 5),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                  ),
                ),
                borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.withOpacity(0.1))),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots.isEmpty ? [FlSpot(0, 0)] : spots,
                    isCurved: true,
                    color: color,
                    barWidth: 4,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(show: true, color: color.withOpacity(0.1)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<QueryDocumentSnapshot> docs) {
    if (docs.isEmpty) return Center(child: Text("No logs recorded yet."));

    return ListView.builder(
      padding: EdgeInsets.all(20),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        var data = docs[index].data() as Map<String, dynamic>;
        String status = data['status'] ?? "SAFE";
        Timestamp? ts = data['timestamp'] as Timestamp?;

        Color statusColor = status == "DANGER" ? Colors.red : (status == "WARNING" ? Colors.orange : Colors.green);

        return Card(
          elevation: 0,
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: Colors.grey.shade100),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: statusColor.withOpacity(0.1),
              child: Icon(Icons.notifications_active, color: statusColor, size: 20),
            ),
            title: Text("System $status", style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(ts != null
                ? "${ts.toDate().toString().substring(0, 16)}"
                : "Time unavailable"),
            trailing: Text("${data['temp']}°C", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }
}
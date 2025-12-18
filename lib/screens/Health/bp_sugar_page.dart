import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ieee_app_project/models/bp_sugar_model.dart';

class BPSugarPage extends StatefulWidget {
  const BPSugarPage({super.key});

  @override
  State<BPSugarPage> createState() => _BPSugarPageState();
}

class _BPSugarPageState extends State<BPSugarPage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  late User user;
  String viewType = 'daily'; // daily, weekly, monthly
  List<BPSugarReading> readings = [];

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser!;
    _loadReadings();
  }

  Future<void> _loadReadings() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bp_sugar_readings')
          .orderBy('timestamp', descending: true)
          .get();

      setState(() {
        readings = snapshot.docs
            .map((doc) => BPSugarReading.fromMap(doc.data(), doc.id))
            .toList();
      });
    } catch (e) {
      print('Error loading readings: $e');
    }
  }

  List<BPSugarReading> getFilteredReadings() {
    final now = DateTime.now();
    if (viewType == 'daily') {
      return readings.where((r) {
        return r.timestamp.day == now.day &&
            r.timestamp.month == now.month &&
            r.timestamp.year == now.year;
      }).toList();
    } else if (viewType == 'weekly') {
      final sevenDaysAgo = now.subtract(Duration(days: 7));
      return readings.where((r) => r.timestamp.isAfter(sevenDaysAgo)).toList();
    } else {
      final thirtyDaysAgo = now.subtract(Duration(days: 30));
      return readings.where((r) => r.timestamp.isAfter(thirtyDaysAgo)).toList();
    }
  }

  Future<void> _deleteReading(String readingId) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bp_sugar_readings')
          .doc(readingId)
          .delete();
      await _loadReadings();
      Fluttertoast.showToast(msg: 'Reading deleted successfully');
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error deleting reading');
    }
  }

  @override
  Widget build(BuildContext context) {
    var h = MediaQuery.of(context).size.height;
    var w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'BP & Sugar Tracker',
          style: GoogleFonts.montserrat(
            fontSize: w / 17,
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: FaIcon(FontAwesomeIcons.angleLeft),
          color: Colors.black,
        ),
      ),
      body: Column(
        children: [
          // View Type Selector
          Padding(
            padding: EdgeInsets.all(w / 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildViewButton('Daily', 'daily', w),
                _buildViewButton('Weekly', 'weekly', w),
                _buildViewButton('Monthly', 'monthly', w),
              ],
            ),
          ),
          // Summary Cards
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w / 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryCard('Last BP', 'readings', w, h),
                _buildSummaryCard('Last Sugar', 'readings', w, h),
              ],
            ),
          ),
          SizedBox(height: h / 40),
          // Readings List
          Expanded(
            child: getFilteredReadings().isEmpty
                ? Center(
                    child: Text(
                      'No readings for this period',
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: w / 22,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: w / 20),
                    itemCount: getFilteredReadings().length,
                    itemBuilder: (context, index) {
                      final reading = getFilteredReadings()[index];
                      return _buildReadingCard(reading, w, h);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF7FB77E),
        onPressed: () => _showAddReadingDialog(context, w, h),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildViewButton(String label, String value, double w) {
    bool isActive = viewType == value;
    return GestureDetector(
      onTap: () => setState(() => viewType = value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: w / 20, vertical: w / 50),
        decoration: BoxDecoration(
          color: isActive ? Color(0xFF7FB77E) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: w / 28,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String type, double w, double h) {
    final filtered = getFilteredReadings();
    if (filtered.isEmpty) {
      return Container(
        width: w / 2.5,
        padding: EdgeInsets.all(w / 25),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: w / 30,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: h / 60),
            Text(
              'N/A',
              style: GoogleFonts.poppins(
                fontSize: w / 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    final latest = filtered.first;
    String displayText = '';
    if (title.contains('BP')) {
      displayText = '${latest.systolic}/${latest.diastolic}';
    } else {
      displayText = '${latest.sugarLevel.toStringAsFixed(0)} mg/dL';
    }

    return Container(
      width: w / 2.5,
      padding: EdgeInsets.all(w / 25),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: w / 30,
              fontWeight: FontWeight.w500,
              color: Colors.blue[900],
            ),
          ),
          SizedBox(height: h / 60),
          Text(
            displayText,
            style: GoogleFonts.poppins(
              fontSize: w / 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard(BPSugarReading reading, double w, double h) {
    Color bpColor;
    if (reading.systolic < 120 && reading.diastolic < 80) {
      bpColor = Colors.green;
    } else if (reading.systolic < 140 && reading.diastolic < 90) {
      bpColor = Colors.orange;
    } else {
      bpColor = Colors.red;
    }

    Color sugarColor;
    if (reading.sugarLevel < 100) {
      sugarColor = Colors.green;
    } else if (reading.sugarLevel < 125) {
      sugarColor = Colors.orange;
    } else {
      sugarColor = Colors.red;
    }

    return Container(
      margin: EdgeInsets.only(bottom: h / 40),
      padding: EdgeInsets.all(w / 25),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${reading.getFormattedDate()} at ${reading.getFormattedTime()}',
                style: GoogleFonts.poppins(
                  fontSize: w / 28,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: () => _deleteReading(reading.id!),
                child: Icon(Icons.delete, color: Colors.red, size: w / 20),
              ),
            ],
          ),
          SizedBox(height: h / 60),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Blood Pressure',
                    style: GoogleFonts.poppins(
                      fontSize: w / 32,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: h / 100),
                  Row(
                    children: [
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: w / 40, vertical: h / 200),
                        decoration: BoxDecoration(
                          color: bpColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${reading.systolic.toStringAsFixed(0)}/${reading.diastolic.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: w / 26,
                            fontWeight: FontWeight.bold,
                            color: bpColor,
                          ),
                        ),
                      ),
                      SizedBox(width: w / 40),
                      Text(
                        reading.getBPStatus(),
                        style: GoogleFonts.poppins(
                          fontSize: w / 32,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Blood Sugar',
                    style: GoogleFonts.poppins(
                      fontSize: w / 32,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: h / 100),
                  Row(
                    children: [
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: w / 40, vertical: h / 200),
                        decoration: BoxDecoration(
                          color: sugarColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${reading.sugarLevel.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: w / 26,
                            fontWeight: FontWeight.bold,
                            color: sugarColor,
                          ),
                        ),
                      ),
                      SizedBox(width: w / 40),
                      Text(
                        reading.getSugarStatus(),
                        style: GoogleFonts.poppins(
                          fontSize: w / 32,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          if (reading.notes.isNotEmpty) ...[
            SizedBox(height: h / 60),
            Text(
              'Notes: ${reading.notes}',
              style: GoogleFonts.poppins(
                fontSize: w / 32,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  void _showAddReadingDialog(BuildContext context, double w, double h) {
    final systolicController = TextEditingController();
    final diastolicController = TextEditingController();
    final sugarController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add New Reading'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: systolicController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Systolic BP (e.g., 120)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: h / 40),
              TextField(
                controller: diastolicController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Diastolic BP (e.g., 80)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: h / 40),
              TextField(
                controller: sugarController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Blood Sugar (mg/dL)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: h / 40),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _saveReading(
              systolicController,
              diastolicController,
              sugarController,
              notesController,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF7FB77E),
            ),
            child: Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReading(
    TextEditingController systolicController,
    TextEditingController diastolicController,
    TextEditingController sugarController,
    TextEditingController notesController,
  ) async {
    try {
      final systolic = double.parse(systolicController.text);
      final diastolic = double.parse(diastolicController.text);
      final sugar = double.parse(sugarController.text);

      if (systolic < 0 || diastolic < 0 || sugar < 0) {
        Fluttertoast.showToast(msg: 'Please enter valid values');
        return;
      }

      final reading = BPSugarReading(
        systolic: systolic,
        diastolic: diastolic,
        sugarLevel: sugar,
        timestamp: DateTime.now(),
        notes: notesController.text,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bp_sugar_readings')
          .add(reading.toMap());

      await _loadReadings();
      Navigator.pop(context);
      Fluttertoast.showToast(msg: 'Reading saved successfully');
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error saving reading: $e');
    }
  }
}

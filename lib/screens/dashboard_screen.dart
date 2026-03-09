import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/glass_card.dart';
import '../widgets/scanner_button.dart';
import '../widgets/feature_button.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/qr_scanner_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _startScan() async {
    final status = await Permission.camera.request();

    if (!mounted) return;

    if (status.isGranted) {
      showDialog(
        context: context,
        builder: (context) => const QRScannerDialog(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Camera permission required")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomCardHeight = size.height * 0.48;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1020),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              Image.asset(
                "assets/hdfc_logo.png",
                height: 24,
              ),

              const SizedBox(height: 40),

              Text(
                "Hello,",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),

              const Text(
                "ABDUL MANSOORI",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              Text(
                "Cust ID *****2883",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),

              const Spacer(),

              Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: SizedBox(
                      height: bottomCardHeight,
                      child: GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(25, 80, 25, 40),
                          child: Column(
                            children: [
                              const Text(
                                "Frequently used features & special offers at your fingerprints",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white70),
                              ),

                              const SizedBox(height: 25),

                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  FeatureButton(
                                    icon: Icons.attach_money,
                                    label: "SEND MONEY",
                                    color: Colors.greenAccent,
                                  ),
                                  FeatureButton(
                                    icon: Icons.receipt_long,
                                    label: "PAY BILLS",
                                    color: Colors.blueAccent,
                                  ),
                                  FeatureButton(
                                    icon: Icons.workspace_premium,
                                    label: "PRODUCTS & SERVICES",
                                    color: Colors.orangeAccent,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 30),

                              FingerprintButton(
                                onTap: () {},
                              ),

                              const SizedBox(height: 20),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Or, login with mPIN",
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "Forgot mPIN?",
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 0,
                    child: ScannerButton(onTap: _startScan),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
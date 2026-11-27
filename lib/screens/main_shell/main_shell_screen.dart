import 'package:flutter/material.dart';
// import '../../core/constants/app_colors.dart';
import '../../core/utils/localization.dart';
import '../../widgets/app_header.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../home/home_screen.dart';
import '../local/local_screen.dart';
import '../news_wire/news_wire_screen.dart';
import '../reports/my_reports_screen.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../../widgets/location_selector.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;
  final bool isReporter;
  final String? reporterId;
  const MainShellScreen({super.key, this.initialIndex = 0, this.isReporter = false, this.reporterId});
  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int index;
  String localFilter = 'All Local';
  String wireCategory = 'All';
  @override
  void initState() { super.initState(); index = widget.initialIndex; }

  void _selectChip(String name) {
    if (name == 'For You') setState(() => index = 0);
    if (name == 'Mandal') setState(() { localFilter = 'Mandal'; index = 1; });
    if (name == 'District') setState(() { wireCategory = 'District'; index = 2; });
    if (name == 'Breaking') setState(() { wireCategory = 'Breaking'; index = 2; });
    if (name == 'Bureau Updates') Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        isReporter: widget.isReporter,
        reporterId: widget.reporterId,
        onOpenReports: () => setState(() => index = 3),
      ),
      LocalScreen(key: ValueKey('local-$localFilter'), initialFilter: localFilter),
      NewsWireScreen(key: ValueKey('wire-$wireCategory'), initialCategory: wireCategory),
      MyReportsScreen(isReporter: widget.isReporter, reporterId: widget.reporterId),
      ProfileScreen(isReporter: widget.isReporter, reporterId: widget.reporterId),
    ];
    const chips = ['For You', 'Mandal', 'District', 'Bureau Updates', 'Breaking'];
    return Scaffold(
      body: SafeArea(child: Column(children: [
        AppHeader(onHome: () => setState(() => index = 0), onProfile: () => setState(() => index = 4)),
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: LocationSelector(),
              ),
              ...chips.map((label) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(context.tr(label)),
                  backgroundColor: label == 'For You' && index == 0
                      ? const Color(0xFFE0EDFF)
                      : Colors.white,
                  side: BorderSide.none,
                  onPressed: () => _selectChip(label),
                ),
              )),
            ],
          ),
        ),
        Expanded(child: IndexedStack(index: index, children: pages)),
      ])),
      bottomNavigationBar: BottomNavBar(currentIndex: index, onTap: (value) => setState(() {
        index = value;
        if (value == 1) localFilter = 'All Local';
        if (value == 2) wireCategory = 'All';
      })),
    );
  }
}

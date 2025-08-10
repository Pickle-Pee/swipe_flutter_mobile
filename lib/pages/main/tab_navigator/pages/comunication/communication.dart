// communication_tab.dart
import 'package:flutter/material.dart';
import 'package:swiper/http/matches/matches_http.dart';
import 'package:swiper/pages/filter_page/filter_screen.dart';
import 'package:swiper/pages/main/tab_navigator/pages/comunication/swiper.dart';

class CommunicationTab extends StatefulWidget {
  const CommunicationTab({super.key});

  @override
  State<CommunicationTab> createState() => _CommunicationTabState();
}

class _CommunicationTabState extends State<CommunicationTab> {
  Map<String, dynamic>? currentFilters;
  List<UserMatchInfo> listUserMatchInfo = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchMatches();
  }

  void _fetchMatches() async {
    setState(() {
      isLoading = true;
    });
    final matches = await MatchesHttp().getMatches(filters: currentFilters);
    setState(() {
      listUserMatchInfo = matches ?? [];
      isLoading = false;
    });
  }

  Future<void> _openFilterScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FilterScreen(),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      result.removeWhere((key, value) => value == null);
      setState(() {
        currentFilters = result.isNotEmpty ? result : null;
      });
      _fetchMatches();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 5),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : listUserMatchInfo.isEmpty
                    ? const Center(
                        child: Text(
                          "Тут пока пусто, но скоро\nтут появятся новые симпатии",
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Swiper(listUserMatchInfo: listUserMatchInfo),
          ),
        ],
      ),
    );
  }
}

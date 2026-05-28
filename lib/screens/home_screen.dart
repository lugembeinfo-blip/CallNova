import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/phone_number.dart';
import '../providers/call_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/spam_card.dart';
import '../widgets/loading_overlay.dart';
import 'call_history_screen.dart';
import 'insights_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  
  // Search state
  PhoneNumber? _searchedNumber;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<CallProvider>().fetchSpamList();
        context.read<CallProvider>().fetchRecentCalls();
      }
    });
  }

  void _handleSearch(String value) async {
    if (value.isEmpty) {
      _clearSearch();
      return;
    }
    
    final provider = context.read<CallProvider>();
    final result = await provider.lookupNumber(value);

    setState(() {
      _searchedNumber = result;
      _hasSearched = true;
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchedNumber = null;
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CallProvider>();
    
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text('CALLNOVA'),
        leading: const Icon(Icons.radar, color: AppTheme.cyan),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.darkBlue, AppTheme.darkBlue.withValues(alpha: 0.8)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: _currentIndex == 0 ? _buildSpamList(provider) : const CallHistoryView(),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _currentIndex == 0 ? _buildFAB() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.darkBlue,
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            _clearSearch();
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.transparent,
          selectedItemColor: AppTheme.cyan,
          unselectedItemColor: Colors.white38,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.shield_outlined), activeIcon: Icon(Icons.shield), label: 'Protection'),
            BottomNavigationBarItem(icon: Icon(Icons.history_outlined), activeIcon: Icon(Icons.history), label: 'Recent'),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, '/report'),
      backgroundColor: AppTheme.cyan,
      foregroundColor: AppTheme.darkBlue,
      elevation: 12,
      icon: const Icon(Icons.report_gmailerrorred),
      label: const Text('REPORT SPAM', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }

  Widget _buildSpamList(CallProvider provider) {
    return LoadingOverlay(
      isLoading: provider.isLoading && !_hasSearched,
      child: Column(
        children: [
          _buildSearchHeader(),
          if (!_hasSearched) _buildHistoryRow(provider),
          Expanded(
            child: _hasSearched 
              ? _buildSearchResultView()
              : _buildGlobalSpamList(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResultView() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'SEARCH RESULT',
              style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ),
          const SizedBox(height: 16),
          if (_searchedNumber != null) ...[
            SpamCard(phoneNumber: _searchedNumber!),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.cyan.withValues(alpha: 0.1),
                foregroundColor: AppTheme.cyan,
                elevation: 0,
                side: const BorderSide(color: AppTheme.cyan, width: 0.5),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InsightsScreen(phoneNumber: _searchedNumber!)),
              ),
              icon: const Icon(Icons.insights_rounded),
              label: const Text('VIEW FULL INSIGHTS'),
            ),
          ] else
            const Center(child: Text('No results found.', style: TextStyle(color: Colors.white54))),
          
          TextButton(
            onPressed: _clearSearch,
            child: const Text('CLEAR SEARCH', style: TextStyle(color: Colors.white38, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalSpamList(CallProvider provider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.cyan, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'GLOBAL SPAM THREATS',
                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: provider.fetchSpamList,
                child: const Text('SYNC NOW', style: TextStyle(color: AppTheme.cyan, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.spamList.isEmpty && !provider.isLoading
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: AppTheme.cyan,
                  onRefresh: provider.fetchSpamList,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    itemCount: provider.spamList.length,
                    itemBuilder: (context, index) => SpamCard(phoneNumber: provider.spamList[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildHistoryRow(CallProvider provider) {
    if (provider.searchHistory.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text('RECENT SEARCHES', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.searchHistory.length,
            itemBuilder: (context, index) {
              final item = provider.searchHistory[index];
              return _buildHistoryItem(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(color: AppTheme.secondaryBlue, borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          _searchController.text = item['phoneNumber'];
          _handleSearch(item['phoneNumber']);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item['displayName'] ?? 'Unknown', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(item['phoneNumber'], style: const TextStyle(fontSize: 10, color: Colors.white38), maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppTheme.secondaryBlue,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Live Lookup', style: TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search any number...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.cyan),
              suffixIcon: _hasSearched 
                ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.white38),
                    onPressed: _clearSearch,
                  )
                : IconButton(
                    icon: const Icon(Icons.arrow_forward, color: AppTheme.cyan),
                    onPressed: () => _handleSearch(_searchController.text),
                  ),
              filled: true,
              fillColor: AppTheme.darkBlue,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
            onSubmitted: _handleSearch,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: constraints.maxHeight > 300 ? constraints.maxHeight : 300,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.shield_outlined, size: 64, color: Colors.white10),
              SizedBox(height: 16),
              Text('Your system is clean.', style: TextStyle(color: Colors.white38)),
            ],
          ),
        ),
      ),
    );
  }
}

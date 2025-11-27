import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/hamal.dart';

class HamalsScreen extends StatefulWidget {
  const HamalsScreen({Key? key}) : super(key: key);

  @override
  State<HamalsScreen> createState() => _HamalsScreenState();
}

class _HamalsScreenState extends State<HamalsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  bool _sortByDue = false;

  List<Hamal> _hamals = [
    Hamal(
      id: '1',
      name: 'Rajesh Kumar',
      mobileNumber: '9876543210',
      address: 'Kharadi, Pune',
      dueAmount: 1250.0,
      totalEarnings: 15000.0,
      workDays: 25,
      rating: 4.5,
      isActive: true,
      joinDate: '2023-01-15',
      recentWork: [
        WorkEntry(type: 'Loading', hours: 4, amount: 800.0, date: '2024-01-15'),
        WorkEntry(type: 'Unloading', hours: 3, amount: 450.0, date: '2024-01-14'),
      ],
    ),
    Hamal(
      id: '2',
      name: 'Santosh Patil',
      mobileNumber: '9876543211',
      address: 'Wagholi, Pune',
      dueAmount: 800.0,
      totalEarnings: 12500.0,
      workDays: 20,
      rating: 4.2,
      isActive: true,
      joinDate: '2023-03-20',
      recentWork: [
        WorkEntry(type: 'Loading', hours: 2, amount: 400.0, date: '2024-01-15'),
        WorkEntry(type: 'Sorting', hours: 3, amount: 400.0, date: '2024-01-13'),
      ],
    ),
    Hamal(
      id: '3',
      name: 'Ravi Sharma',
      mobileNumber: '9876543213',
      address: 'Hadapsar, Pune',
      dueAmount: 0.0,
      totalEarnings: 18500.0,
      workDays: 30,
      rating: 4.8,
      isActive: true,
      joinDate: '2022-11-10',
      recentWork: [
        WorkEntry(type: 'Loading', hours: 5, amount: 1000.0, date: '2024-01-15'),
        WorkEntry(type: 'Unloading', hours: 4, amount: 600.0, date: '2024-01-14'),
      ],
    ),
    Hamal(
      id: '4',
      name: 'Sunil Jadhav',
      mobileNumber: '9876543214',
      address: 'Viman Nagar, Pune',
      dueAmount: 2100.0,
      totalEarnings: 8500.0,
      workDays: 15,
      rating: 3.9,
      isActive: false,
      joinDate: '2023-06-05',
      recentWork: [
        WorkEntry(type: 'Loading', hours: 3, amount: 600.0, date: '2024-01-12'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Hamal> get filteredHamals {
    List<Hamal> filtered = _hamals.where((hamal) {
      final matchesSearch = hamal.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          hamal.address!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          hamal.mobileNumber.contains(_searchQuery);

      switch (_selectedFilter) {
        case 'Active':
          return matchesSearch && hamal.isActive;
        case 'Inactive':
          return matchesSearch && !hamal.isActive;
        case 'With Dues':
          return matchesSearch && hamal.dueAmount > 0;
        case 'No Dues':
          return matchesSearch && hamal.dueAmount == 0;
        default:
          return matchesSearch;
      }
    }).toList();

    if (_sortByDue) {
      filtered.sort((a, b) => b.dueAmount.compareTo(a.dueAmount));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hamal Management', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryGreen.withOpacity(0.8), AppTheme.primaryGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(_sortByDue ? Icons.sort : Icons.sort_by_alpha),
            onPressed: () {
              setState(() {
                _sortByDue = !_sortByDue;
              });
            },
            tooltip: _sortByDue ? 'Sort by Name' : 'Sort by Due Amount',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _animationController.reset();
              _animationController.forward();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data refreshed!'), backgroundColor: AppTheme.primaryGreen),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search and Filter Section
                _buildSearchAndFilterSection(),
                const SizedBox(height: 16),

                // Statistics Cards
                _buildStatisticsCards(),
                const SizedBox(height: 16),

                // Add New Hamal Button
                _buildAddHamalButton(),
                const SizedBox(height: 16),

                // Filter Chips
                _buildFilterChips(),
                const SizedBox(height: 16),

                // Hamals List Header
                _buildListHeader(),
                const SizedBox(height: 8),

                // Hamals List
                Expanded(
                  child: filteredHamals.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    itemCount: filteredHamals.length,
                    itemBuilder: (context, index) {
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200 + (index * 50)),
                        curve: Curves.easeOutBack,
                        child: _buildEnhancedHamalCard(filteredHamals[index], index),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHamalDialog,
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add),
        label: const Text('Add Hamal'),
      ),
    );
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search hamals by name, address or phone...',
          prefixIcon: Icon(Icons.search, color: AppTheme.primaryGreen),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
      ),
    );
  }

  Widget _buildStatisticsCards() {
    final totalHamals = _hamals.length;
    final activeHamals = _hamals.where((h) => h.isActive).length;
    final totalDues = _hamals.fold(0.0, (sum, hamal) => sum + hamal.dueAmount);
    final avgRating = _hamals.fold(0.0, (sum, hamal) => sum + hamal.rating) / totalHamals;

    return Row(
      children: [
        Expanded(child: _buildStatCard('Total Hamals', '$totalHamals', Icons.people, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Active', '$activeHamals', Icons.check_circle, Colors.green)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Total Dues', '₹${_formatAmount(totalDues)}', Icons.payment, Colors.red)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddHamalButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _showAddHamalDialog,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Add New Hamal', style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Active', 'Inactive', 'With Dues', 'No Dues'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.grey[100],
              selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
              checkmarkColor: AppTheme.primaryGreen,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primaryGreen : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListHeader() {
    return Row(
      children: [
        Text(
          'All Hamals (${filteredHamals.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        if (filteredHamals.isNotEmpty)
          Text(
            'Total Dues: ₹${_formatAmount(filteredHamals.fold(0.0, (sum, h) => sum + h.dueAmount))}',
            style: TextStyle(fontSize: 14, color: Colors.red[600], fontWeight: FontWeight.w500),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No hamals found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
                _selectedFilter = 'All';
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedHamalCard(Hamal hamal, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hamal.isActive
              ? (hamal.dueAmount > 0 ? Colors.orange.withOpacity(0.3) : Colors.green.withOpacity(0.3))
              : Colors.grey.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: _buildHamalAvatar(hamal),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  hamal.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildStatusBadge(hamal),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildContactInfo(hamal),
              const SizedBox(height: 8),
              _buildRatingAndStats(hamal),
              if (hamal.dueAmount > 0) ...[
                const SizedBox(height: 12),
                _buildDueAmountChip(hamal.dueAmount),
              ],
            ],
          ),
          children: [
            _buildExpandedContent(hamal),
          ],
        ),
      ),
    );
  }

  Widget _buildHamalAvatar(Hamal hamal) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hamal.isActive
              ? [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.7)]
              : [Colors.grey, Colors.grey.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Center(
        child: Text(
          hamal.name.substring(0, 1).toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(Hamal hamal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: hamal.isActive ? Colors.green.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        hamal.isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: hamal.isActive ? Colors.green : Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildContactInfo(Hamal hamal) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                hamal.address ?? 'No address',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.phone, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              hamal.mobileNumber,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(width: 16),
            Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              '${hamal.workDays} days',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingAndStats(Hamal hamal) {
    return Row(
      children: [
        Row(
          children: List.generate(5, (index) {
            return Icon(
              index < hamal.rating.floor() ? Icons.star : Icons.star_border,
              size: 16,
              color: Colors.amber,
            );
          }),
        ),
        const SizedBox(width: 8),
        Text(
          '${hamal.rating}',
          style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 16),
        Text(
          '₹${_formatAmount(hamal.totalEarnings)} earned',
          style: TextStyle(color: AppTheme.primaryGreen, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildDueAmountChip(double dueAmount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber, size: 16, color: Colors.red[700]),
          const SizedBox(width: 4),
          Text(
            'Due: ₹${_formatAmount(dueAmount)}',
            style: TextStyle(
              color: Colors.red[700],
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(Hamal hamal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 8),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showPaymentDialog(hamal),
                icon: const Icon(Icons.payment, size: 18),
                label: const Text('Add Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hamal.dueAmount > 0 ? AppTheme.primaryGreen : AppTheme.accentBrown,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showWorkEntryDialog(hamal),
                icon: const Icon(Icons.work, size: 18),
                label: const Text('Add Work'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  side: BorderSide(color: AppTheme.primaryGreen),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Recent Work Section
        const Text(
          'Recent Work History',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (hamal.recentWork.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('No recent work entries', style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          ...hamal.recentWork.take(3).map((work) => _buildWorkEntry(work)).toList(),

        const SizedBox(height: 16),

        // Contact Actions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildContactAction(Icons.phone, 'Call', Colors.green, () => _makePhoneCall(hamal.mobileNumber)),
            _buildContactAction(Icons.message, 'SMS', Colors.blue, () => _sendSMS(hamal.mobileNumber)),
            _buildContactAction(Icons.edit, 'Edit', Colors.orange, () => _showEditHamalDialog(hamal)),
            _buildContactAction(
              hamal.isActive ? Icons.person_remove : Icons.person_add,
              hamal.isActive ? 'Deactivate' : 'Activate',
              hamal.isActive ? Colors.red : Colors.green,
                  () => _toggleHamalStatus(hamal),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWorkEntry(WorkEntry work) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _getWorkIcon(work.type),
              size: 16,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${work.type} - ${work.hours} hours',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (work.date != null)
                  Text(
                    work.date!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          Text(
            '₹${work.amount.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen),
          ),
        ],
      ),
    );
  }

  Widget _buildContactAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  IconData _getWorkIcon(String workType) {
    switch (workType.toLowerCase()) {
      case 'loading':
        return Icons.upload;
      case 'unloading':
        return Icons.download;
      case 'sorting':
        return Icons.sort;
      case 'packing':
        return Icons.inventory;
      default:
        return Icons.work;
    }
  }

  // Dialog methods
  void _showAddHamalDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person_add, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Add New Hamal'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Mobile Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addNewHamal();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Add Hamal'),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(Hamal hamal) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.payment, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            Text('Add Payment - ${hamal.name}'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hamal.dueAmount > 0) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Current Due: ₹${hamal.dueAmount.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: amountController,
                decoration: InputDecoration(
                  labelText: 'Payment Amount',
                  prefixText: '₹',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear_all),
                    onPressed: () {
                      amountController.text = hamal.dueAmount.toStringAsFixed(0);
                    },
                    tooltip: 'Clear full due',
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processPayment(hamal, amountController.text, notesController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Add Payment'),
          ),
        ],
      ),
    );
  }

  void _showWorkEntryDialog(Hamal hamal) {
    final TextEditingController hoursController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    String selectedWorkType = 'Loading';
    final workTypes = ['Loading', 'Unloading', 'Sorting', 'Packing', 'Cleaning'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.work, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text('Add Work - ${hamal.name}'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedWorkType,
                  decoration: const InputDecoration(
                    labelText: 'Work Type',
                    border: OutlineInputBorder(),
                  ),
                  items: workTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(_getWorkIcon(type), size: 20),
                          const SizedBox(width: 8),
                          Text(type),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedWorkType = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Hours Worked',
                    border: OutlineInputBorder(),
                    suffixText: 'hours',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    // Auto-calculate amount based on hours (₹200 per hour)
                    if (value.isNotEmpty) {
                      final hours = double.tryParse(value) ?? 0;
                      amountController.text = (hours * 200).toStringAsFixed(0);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _addWorkEntry(hamal, selectedWorkType, hoursController.text, amountController.text);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
              child: const Text('Add Work'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditHamalDialog(Hamal hamal) {
    final nameController = TextEditingController(text: hamal.name);
    final phoneController = TextEditingController(text: hamal.mobileNumber);
    final addressController = TextEditingController(text: hamal.address);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.edit, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Edit Hamal Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateHamalDetails(hamal, nameController.text, phoneController.text, addressController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // Action methods
  void _addNewHamal() {
    // Simulate adding new hamal
    final newHamal = Hamal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'New Hamal',
      mobileNumber: '9876543215',
      address: 'Pune',
      dueAmount: 0.0,
      totalEarnings: 0.0,
      workDays: 0,
      rating: 4.0,
      isActive: true,
      joinDate: DateTime.now().toString().substring(0, 10),
      recentWork: [],
    );

    setState(() {
      _hamals.add(newHamal);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('New hamal added successfully!'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _processPayment(Hamal hamal, String amountText, String notes) {
    final amount = double.tryParse(amountText) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      hamal.dueAmount = (hamal.dueAmount - amount).clamp(0.0, double.infinity);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Payment of ₹${amount.toStringAsFixed(0)} added for ${hamal.name}'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              hamal.dueAmount += amount;
            });
          },
        ),
      ),
    );
  }

  void _addWorkEntry(Hamal hamal, String workType, String hoursText, String amountText) {
    final hours = double.tryParse(hoursText) ?? 0.0;
    final amount = double.tryParse(amountText) ?? 0.0;

    if (hours <= 0 || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid hours and amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final workEntry = WorkEntry(
      type: workType,
      hours: hours.toInt(),
      amount: amount,
      date: DateTime.now().toString().substring(0, 10),
    );

    setState(() {
      hamal.recentWork.insert(0, workEntry);
      hamal.dueAmount += amount;
      hamal.totalEarnings += amount;
      hamal.workDays += 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Work entry added: $workType - $hours hours'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _updateHamalDetails(Hamal hamal, String name, String phone, String address) {
    setState(() {
      hamal.name = name;
      hamal.mobileNumber = phone;
      hamal.address = address;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Hamal details updated successfully!'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _toggleHamalStatus(Hamal hamal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${hamal.isActive ? 'Deactivate' : 'Activate'} Hamal'),
        content: Text(
          'Are you sure you want to ${hamal.isActive ? 'deactivate' : 'activate'} ${hamal.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                hamal.isActive = !hamal.isActive;
              });
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${hamal.name} ${hamal.isActive ? 'activated' : 'deactivated'}'),
                  backgroundColor: hamal.isActive ? AppTheme.primaryGreen : Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: hamal.isActive ? Colors.red : AppTheme.primaryGreen,
            ),
            child: Text(hamal.isActive ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );
  }

  void _makePhoneCall(String phoneNumber) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling $phoneNumber...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _sendSMS(String phoneNumber) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening SMS for $phoneNumber...'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

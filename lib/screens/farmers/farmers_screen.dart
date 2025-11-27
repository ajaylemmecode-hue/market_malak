import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/farmer.dart';

class FarmersScreen extends StatefulWidget {
  const FarmersScreen({Key? key}) : super(key: key);

  @override
  State<FarmersScreen> createState() => _FarmersScreenState();
}

class _FarmersScreenState extends State<FarmersScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  List<EnhancedFarmer> _farmers = [
    EnhancedFarmer(
      id: '1',
      name: 'Ramesh Kumar',
      mobileNumber: '9876543210',
      address: 'Kharadi, Pune',
      dueAmount: 2250.0,
      totalEarnings: 45000.0,
      joinDate: '2023-01-15',
      aadharNumber: '1234-5678-9012',
      produce: [
        Produce(
          name: 'Tomatoes',
          quantity: 450.0,
          unit: 'kg',
          ratePerUnit: 25.0,
          totalAmount: 11250.0,
          date: '2024-01-15',
          quality: 'A Grade',
        ),
        Produce(
          name: 'Onions',
          quantity: 320.0,
          unit: 'kg',
          ratePerUnit: 18.0,
          totalAmount: 5760.0,
          date: '2024-01-14',
          quality: 'B Grade',
        ),
      ],
      payments: [
        Payment(
          amount: 8000.0,
          date: '2024-01-14',
          method: 'Cash',
          reference: 'PAY001',
        ),
        Payment(
          amount: 5500.0,
          date: '2024-01-10',
          method: 'UPI',
          reference: 'PAY002',
        ),
      ],
    ),
    EnhancedFarmer(
      id: '2',
      name: 'Suresh Patil',
      mobileNumber: '9876543211',
      address: 'Wagholi, Pune',
      dueAmount: 1800.0,
      totalEarnings: 32000.0,
      joinDate: '2023-03-20',
      aadharNumber: '2345-6789-0123',
      produce: [
        Produce(
          name: 'Potatoes',
          quantity: 280.0,
          unit: 'kg',
          ratePerUnit: 22.0,
          totalAmount: 6160.0,
          date: '2024-01-15',
          quality: 'A Grade',
        ),
      ],
      payments: [
        Payment(
          amount: 4360.0,
          date: '2024-01-12',
          method: 'Bank Transfer',
          reference: 'PAY003',
        ),
      ],
    ),
    EnhancedFarmer(
      id: '3',
      name: 'Vijay Singh',
      mobileNumber: '9876543212',
      address: 'Hadapsar, Pune',
      dueAmount: 0.0,
      totalEarnings: 28000.0,
      joinDate: '2022-11-10',
      aadharNumber: '3456-7890-1234',
      produce: [
        Produce(
          name: 'Cabbage',
          quantity: 200.0,
          unit: 'kg',
          ratePerUnit: 15.0,
          totalAmount: 3000.0,
          date: '2024-01-13',
          quality: 'A Grade',
        ),
      ],
      payments: [
        Payment(
          amount: 3000.0,
          date: '2024-01-13',
          method: 'Cash',
          reference: 'PAY004',
        ),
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

  List<EnhancedFarmer> get filteredFarmers {
    return _farmers.where((farmer) {
      final matchesSearch = farmer.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          farmer.address!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          farmer.mobileNumber.contains(_searchQuery);

      switch (_selectedFilter) {
        case 'With Dues':
          return matchesSearch && farmer.dueAmount > 0;
        case 'No Dues':
          return matchesSearch && farmer.dueAmount == 0;
        case 'High Earners':
          return matchesSearch && farmer.totalEarnings > 30000;
        default:
          return matchesSearch;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Farmers (${_farmers.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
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
            icon: const Icon(Icons.download_rounded),
            onPressed: _exportAllFarmersData,
            tooltip: 'Export All Data',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _animationController.reset();
              _animationController.forward();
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
                // Search and Stats Section
                _buildSearchAndStatsSection(),
                const SizedBox(height: 16),

                // Filter Chips
                _buildFilterChips(),
                const SizedBox(height: 16),

                // Add New Farmer Button
                _buildAddFarmerButton(),
                const SizedBox(height: 16),

                // Farmers List Header
                _buildListHeader(),
                const SizedBox(height: 8),

                // Farmers List
                Expanded(
                  child: filteredFarmers.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    itemCount: filteredFarmers.length,
                    itemBuilder: (context, index) {
                      return _buildEnhancedFarmerCard(filteredFarmers[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddFarmerDialog,
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Farmer'),
      ),
    );
  }

  Widget _buildSearchAndStatsSection() {
    final totalDues = _farmers.fold(0.0, (sum, farmer) => sum + farmer.dueAmount);
    final totalEarnings = _farmers.fold(0.0, (sum, farmer) => sum + farmer.totalEarnings);

    return Column(
      children: [
        // Search Bar
        Container(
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
              hintText: 'Search farmers by name, address or phone...',
              prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primaryGreen),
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
        ),
        const SizedBox(height: 16),

        // Stats Cards
        Row(
          children: [
            Expanded(child: _buildStatCard('Total Farmers', '${_farmers.length}', Icons.people_rounded, Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('Total Dues', '₹${_formatAmount(totalDues)}', Icons.payment_rounded, Colors.red)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard('Total Earnings', '₹${_formatAmount(totalEarnings)}', Icons.trending_up_rounded, Colors.green)),
          ],
        ),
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'With Dues', 'No Dues', 'High Earners'];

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

  Widget _buildAddFarmerButton() {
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
        onPressed: _showAddFarmerDialog,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add New Farmer', style: TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildListHeader() {
    return Row(
      children: [
        Text(
          'All Farmers (${filteredFarmers.length})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        if (filteredFarmers.isNotEmpty)
          Text(
            'Total Dues: ₹${_formatAmount(filteredFarmers.fold(0.0, (sum, f) => sum + f.dueAmount))}',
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
          Icon(Icons.people_outline_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No farmers found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first farmer to get started',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedFarmerCard(EnhancedFarmer farmer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: farmer.dueAmount > 0 ? Colors.red.withOpacity(0.3) : Colors.green.withOpacity(0.3),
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
          leading: _buildFarmerAvatar(farmer),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  farmer.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              if (farmer.dueAmount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '₹${_formatAmount(farmer.dueAmount)}',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildContactInfo(farmer),
              const SizedBox(height: 8),
              _buildFarmerStats(farmer),
            ],
          ),
          children: [
            _buildExpandedContent(farmer),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmerAvatar(EnhancedFarmer farmer) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: farmer.dueAmount > 0
              ? [Colors.red, Colors.red.withOpacity(0.7)]
              : [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Center(
        child: Text(
          farmer.name.substring(0, 1).toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfo(EnhancedFarmer farmer) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.location_on_rounded, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                farmer.address ?? 'No address',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.phone_rounded, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              farmer.mobileNumber,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(width: 16),
            Icon(Icons.calendar_today_rounded, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              'Since ${farmer.joinDate}',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFarmerStats(EnhancedFarmer farmer) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Total: ₹${_formatAmount(farmer.totalEarnings)}',
            style: TextStyle(
              color: AppTheme.primaryGreen,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${farmer.produce.length} products',
            style: const TextStyle(
              color: Colors.blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent(EnhancedFarmer farmer) {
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
                onPressed: () => _showAddPaymentDialog(farmer),
                icon: const Icon(Icons.payment_rounded, size: 18),
                label: const Text('Add Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: farmer.dueAmount > 0 ? AppTheme.primaryGreen : AppTheme.accentBrown,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showAddProduceDialog(farmer),
                icon: const Icon(Icons.agriculture_rounded, size: 18),
                label: const Text('Add Produce'),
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

        // Produce Section
        const Text(
          'Recent Produce',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (farmer.produce.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('No produce entries yet', style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          ...farmer.produce.take(3).map((produce) => _buildProduceEntry(produce)).toList(),

        const SizedBox(height: 16),

        // Payment History
        const Text(
          'Payment History',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (farmer.payments.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('No payment history', style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          ...farmer.payments.take(3).map((payment) => _buildPaymentEntry(payment)).toList(),

        const SizedBox(height: 16),

        // Contact and Action Options
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(Icons.phone_rounded, 'Call', Colors.green, () => _makePhoneCall(farmer.mobileNumber)),
            _buildActionButton(Icons.message_rounded, 'SMS', Colors.blue, () => _sendSMS(farmer.mobileNumber)),
            _buildActionButton(Icons.edit_rounded, 'Edit', Colors.orange, () => _showEditFarmerDialog(farmer)),
            _buildActionButton(Icons.picture_as_pdf_rounded, 'PDF', Colors.red, () => _generateFarmerPDF(farmer)),
          ],
        ),
      ],
    );
  }

  Widget _buildProduceEntry(Produce produce) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.agriculture_rounded, size: 16, color: AppTheme.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${produce.name} - ${produce.quantity} ${produce.unit}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '₹${produce.ratePerUnit}/${produce.unit} | ${produce.quality} | ${produce.date}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            '₹${_formatAmount(produce.totalAmount)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentEntry(Payment payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.payment_rounded, size: 16, color: Colors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment via ${payment.method}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${payment.date} | Ref: ${payment.reference}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            '₹${_formatAmount(payment.amount)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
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

  // Dialog methods
  void _showAddFarmerDialog() {
    final nameController = TextEditingController();
    final mobileController = TextEditingController();
    final addressController = TextEditingController();
    final aadharController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person_add_rounded, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Add New Farmer'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: mobileController,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number *',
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
              const SizedBox(height: 16),
              TextField(
                controller: aadharController,
                decoration: const InputDecoration(
                  labelText: 'Aadhar Number',
                  border: OutlineInputBorder(),
                ),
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
              if (nameController.text.isNotEmpty && mobileController.text.isNotEmpty) {
                _addNewFarmer(
                  nameController.text,
                  mobileController.text,
                  addressController.text,
                  aadharController.text,
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Add Farmer'),
          ),
        ],
      ),
    );
  }

  void _showAddPaymentDialog(EnhancedFarmer farmer) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    String selectedMethod = 'Cash';
    final methods = ['Cash', 'UPI', 'Bank Transfer', 'Cheque'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.payment_rounded, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text('Add Payment - ${farmer.name}'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (farmer.dueAmount > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: Colors.orange[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Current Due: ₹${farmer.dueAmount.toStringAsFixed(0)}',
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
                        amountController.text = farmer.dueAmount.toStringAsFixed(0);
                      },
                      tooltip: 'Clear full due',
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                  ),
                  items: methods.map((method) {
                    return DropdownMenuItem(
                      value: method,
                      child: Text(method),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedMethod = value!;
                    });
                  },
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
                _addPayment(farmer, amountController.text, selectedMethod, notesController.text);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
              child: const Text('Add Payment'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProduceDialog(EnhancedFarmer farmer) {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final rateController = TextEditingController();
    String selectedUnit = 'kg';
    String selectedQuality = 'A Grade';
    final units = ['kg', 'tonnes', 'quintal', 'bags'];
    final qualities = ['A Grade', 'B Grade', 'C Grade', 'Premium'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.agriculture_rounded, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text('Add Produce - ${farmer.name}'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Produce Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          _calculateTotal(quantityController, rateController, setDialogState);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          border: OutlineInputBorder(),
                        ),
                        items: units.map((unit) {
                          return DropdownMenuItem(
                            value: unit,
                            child: Text(unit),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedUnit = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateController,
                  decoration: InputDecoration(
                    labelText: 'Rate per $selectedUnit',
                    prefixText: '₹',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    _calculateTotal(quantityController, rateController, setDialogState);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedQuality,
                  decoration: const InputDecoration(
                    labelText: 'Quality Grade',
                    border: OutlineInputBorder(),
                  ),
                  items: qualities.map((quality) {
                    return DropdownMenuItem(
                      value: quality,
                      child: Text(quality),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedQuality = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Text('Total Amount: '),
                      Text(
                        '₹${_getCalculatedTotal(quantityController.text, rateController.text)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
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
                _addProduce(
                  farmer,
                  nameController.text,
                  quantityController.text,
                  selectedUnit,
                  rateController.text,
                  selectedQuality,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
              child: const Text('Add Produce'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditFarmerDialog(EnhancedFarmer farmer) {
    final nameController = TextEditingController(text: farmer.name);
    final phoneController = TextEditingController(text: farmer.mobileNumber);
    final addressController = TextEditingController(text: farmer.address);
    final aadharController = TextEditingController(text: farmer.aadharNumber);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.edit_rounded, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Edit Farmer Details'),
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
              const SizedBox(height: 16),
              TextField(
                controller: aadharController,
                decoration: const InputDecoration(
                  labelText: 'Aadhar Number',
                  border: OutlineInputBorder(),
                ),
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
              _updateFarmerDetails(farmer, nameController.text, phoneController.text,
                  addressController.text, aadharController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // Action methods
  void _addNewFarmer(String name, String mobile, String address, String aadhar) {
    final newFarmer = EnhancedFarmer(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      mobileNumber: mobile,
      address: address.isEmpty ? null : address,
      dueAmount: 0.0,
      totalEarnings: 0.0,
      joinDate: DateTime.now().toString().substring(0, 10),
      aadharNumber: aadhar,
      produce: [],
      payments: [],
    );

    setState(() {
      _farmers.add(newFarmer);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('New farmer added successfully!'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _addPayment(EnhancedFarmer farmer, String amountText, String method, String notes) {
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

    final payment = Payment(
      amount: amount,
      date: DateTime.now().toString().substring(0, 10),
      method: method,
      reference: 'PAY${DateTime.now().millisecondsSinceEpoch}',
    );

    setState(() {
      farmer.payments.insert(0, payment);
      farmer.dueAmount = (farmer.dueAmount - amount).clamp(0.0, double.infinity);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Text('Payment of ₹${amount.toStringAsFixed(0)} added for ${farmer.name}'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              farmer.payments.removeAt(0);
              farmer.dueAmount += amount;
            });
          },
        ),
      ),
    );
  }

  void _addProduce(EnhancedFarmer farmer, String name, String quantityText, String unit, String rateText, String quality) {
    final quantity = double.tryParse(quantityText) ?? 0.0;
    final rate = double.tryParse(rateText) ?? 0.0;

    if (name.isEmpty || quantity <= 0 || rate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields with valid values'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final totalAmount = quantity * rate;
    final produce = Produce(
      name: name,
      quantity: quantity,
      unit: unit,
      ratePerUnit: rate,
      totalAmount: totalAmount,
      date: DateTime.now().toString().substring(0, 10),
      quality: quality,
    );

    setState(() {
      farmer.produce.insert(0, produce);
      farmer.dueAmount += totalAmount;
      farmer.totalEarnings += totalAmount;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Text('Added $name: ${quantity.toStringAsFixed(1)} $unit'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _updateFarmerDetails(EnhancedFarmer farmer, String name, String phone, String address, String aadhar) {
    setState(() {
      farmer.name = name;
      farmer.mobileNumber = phone;
      farmer.address = address.isEmpty ? null : address;
      farmer.aadharNumber = aadhar;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('Farmer details updated successfully!'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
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

  void _generateFarmerPDF(EnhancedFarmer farmer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
            const SizedBox(width: 8),
            Text('Generate PDF - ${farmer.name}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              title: const Text('Personal Details'),
              value: true,
              onChanged: null,
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Produce History'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Payment History'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Outstanding Dues'),
              value: farmer.dueAmount > 0,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('PDF generated for ${farmer.name}'),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Share',
                    textColor: Colors.white,
                    onPressed: () {},
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Generate PDF'),
          ),
        ],
      ),
    );
  }

  void _exportAllFarmersData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.download_rounded, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Export All Farmers Data'),
          ],
        ),
        content: const Text('This will export all farmers data including produce history and payments to PDF format.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.download_rounded, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Exporting all farmers data...'),
                    ],
                  ),
                  backgroundColor: AppTheme.primaryGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Export'),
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

  void _calculateTotal(TextEditingController quantityController, TextEditingController rateController, StateSetter setDialogState) {
    setDialogState(() {});
  }

  String _getCalculatedTotal(String quantity, String rate) {
    final qty = double.tryParse(quantity) ?? 0.0;
    final rt = double.tryParse(rate) ?? 0.0;
    return (qty * rt).toStringAsFixed(0);
  }
}

// Enhanced Data Models
class EnhancedFarmer {
  String id;
  String name;
  String mobileNumber;
  String? address;
  double dueAmount;
  double totalEarnings;
  String joinDate;
  String aadharNumber;
  List<Produce> produce;
  List<Payment> payments;

  EnhancedFarmer({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.address,
    required this.dueAmount,
    required this.totalEarnings,
    required this.joinDate,
    required this.aadharNumber,
    required this.produce,
    required this.payments,
  });
}

class Produce {
  final String name;
  final double quantity;
  final String unit;
  final double ratePerUnit;
  final double totalAmount;
  final String date;
  final String quality;

  Produce({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.ratePerUnit,
    required this.totalAmount,
    required this.date,
    required this.quality,
  });
}

class Payment {
  final double amount;
  final String date;
  final String method;
  final String reference;

  Payment({
    required this.amount,
    required this.date,
    required this.method,
    required this.reference,
  });
}
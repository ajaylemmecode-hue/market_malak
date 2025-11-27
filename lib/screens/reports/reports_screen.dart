import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  String _selectedPeriod = 'Today';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Dynamic data that changes based on selected period
  Map<String, Map<String, dynamic>> periodData = {
    'Today': {
      'totalSales': 25450.0,
      'transactions': 12,
      'farmersDue': 8200.0,
      'hamalsDue': 3150.0,
      'chartData': [
        {'time': '9AM', 'sales': 2000},
        {'time': '11AM', 'sales': 4500},
        {'time': '1PM', 'sales': 6200},
        {'time': '3PM', 'sales': 8100},
        {'time': '5PM', 'sales': 4650},
      ],
      'topProducts': [
        {'name': 'Tomatoes', 'quantity': '450 kg', 'revenue': 12200},
        {'name': 'Onions', 'quantity': '320 kg', 'revenue': 8450},
        {'name': 'Potatoes', 'quantity': '280 kg', 'revenue': 4800},
      ],
    },
    'This Week': {
      'totalSales': 178150.0,
      'transactions': 84,
      'farmersDue': 32400.0,
      'hamalsDue': 15650.0,
      'chartData': [
        {'time': 'Mon', 'sales': 25450},
        {'time': 'Tue', 'sales': 28300},
        {'time': 'Wed', 'sales': 22100},
        {'time': 'Thu', 'sales': 31200},
        {'time': 'Fri', 'sales': 35600},
        {'time': 'Sat', 'sales': 35500},
      ],
      'topProducts': [
        {'name': 'Tomatoes', 'quantity': '2,850 kg', 'revenue': 75400},
        {'name': 'Onions', 'quantity': '2,240 kg', 'revenue': 58950},
        {'name': 'Potatoes', 'quantity': '1,680 kg', 'revenue': 43800},
      ],
    },
    'This Month': {
      'totalSales': 687250.0,
      'transactions': 312,
      'farmersDue': 89600.0,
      'hamalsDue': 42300.0,
      'chartData': [
        {'time': 'Week 1', 'sales': 145000},
        {'time': 'Week 2', 'sales': 178150},
        {'time': 'Week 3', 'sales': 192300},
        {'time': 'Week 4', 'sales': 171800},
      ],
      'topProducts': [
        {'name': 'Tomatoes', 'quantity': '12,450 kg', 'revenue': 298500},
        {'name': 'Onions', 'quantity': '9,680 kg', 'revenue': 187400},
        {'name': 'Potatoes', 'quantity': '7,200 kg', 'revenue': 201350},
      ],
    },
  };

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
    super.dispose();
  }

  Map<String, dynamic> get currentData => periodData[_selectedPeriod]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports', style: TextStyle(fontWeight: FontWeight.bold)),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with animated text
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Track your business performance',
                        style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Updated ${_getLastUpdated()}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Enhanced Period Selection with animations
                Container(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildEnhancedPeriodButton('Today'),
                      const SizedBox(width: 12),
                      _buildEnhancedPeriodButton('This Week'),
                      const SizedBox(width: 12),
                      _buildEnhancedPeriodButton('This Month'),
                      const SizedBox(width: 12),
                      _buildCustomDateButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Enhanced Summary Cards with gradients
                _buildEnhancedSummaryCard(),
                const SizedBox(height: 20),

                // Enhanced Dues Row with icons and animations
                Row(
                  children: [
                    Expanded(child: _buildEnhancedDueCard(
                      title: 'Dues to Farmers',
                      amount: currentData['farmersDue'],
                      icon: Icons.people_outline,
                      color: Colors.orange,
                      count: '${(currentData['farmersDue'] / 1640).ceil()} farmers',
                    )),
                    const SizedBox(width: 16),
                    Expanded(child: _buildEnhancedDueCard(
                      title: 'Dues to Hamals',
                      amount: currentData['hamalsDue'],
                      icon: Icons.work_outline,
                      color: Colors.blue,
                      count: '${(currentData['hamalsDue'] / 1050).ceil()} hamals',
                    )),
                  ],
                ),
                const SizedBox(height: 24),

                // Performance Trends with real chart
                _buildPerformanceTrendsSection(),
                const SizedBox(height: 24),

                // Top Products Section
                _buildTopProductsSection(),
                const SizedBox(height: 24),

                // Recent Transactions with enhanced UI
                _buildRecentTransactionsSection(),
                const SizedBox(height: 24),

                // Enhanced Action Buttons
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedPeriodButton(String text) {
    bool isSelected = _selectedPeriod == text;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: isSelected ? LinearGradient(
          colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.8)],
        ) : null,
        color: isSelected ? null : Colors.grey[100],
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: isSelected ? [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() => _selectedPeriod = text);
            _animationController.reset();
            _animationController.forward();
          },
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomDateButton() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDateRangePicker(),
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text('Custom', style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.trending_up, color: AppTheme.primaryGreen, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Sales',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                  Text(
                    _selectedPeriod,
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
              const Spacer(),
              Icon(Icons.more_vert, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${_formatAmount(currentData['totalSales'])}',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '+12.5%',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.receipt_long, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                '${currentData['transactions']} transactions',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(width: 16),
              Icon(Icons.schedule, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                'Avg: ₹${(currentData['totalSales'] / currentData['transactions']).toStringAsFixed(0)}',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDueCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required String count,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '₹${_formatAmount(amount)}',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTrendsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Performance Trends',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Icon(Icons.show_chart, color: AppTheme.primaryGreen),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final chartData = currentData['chartData'] as List;
                        if (value.toInt() >= 0 && value.toInt() < chartData.length) {
                          return Text(
                            chartData[value.toInt()]['time'],
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _generateChartSpots(),
                    isCurved: true,
                    color: AppTheme.primaryGreen,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsSection() {
    final topProducts = currentData['topProducts'] as List<Map<String, dynamic>>;

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Top Products',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Icon(Icons.star, color: Colors.amber),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topProducts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final product = topProducts[index];
              return _buildProductItem(product, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(Map<String, dynamic> product, int index) {
    final colors = [Colors.amber, Colors.green, Colors.blue];
    final color = colors[index % colors.length];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  product['quantity'],
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
          Text(
            '₹${_formatAmount(product['revenue'].toDouble())}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Recent Transactions',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Text('View All', style: TextStyle(color: AppTheme.primaryGreen)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) => _buildEnhancedTransactionItem(index),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTransactionItem(int index) {
    final transactions = [
      {'title': 'Sale', 'name': 'Ramesh Kumar', 'date': '2 hours ago', 'amount': 1250, 'type': 'sale'},
      {'title': 'Payment', 'name': 'Suresh Patil', 'date': '4 hours ago', 'amount': 2100, 'type': 'payment'},
      {'title': 'Sale', 'name': 'Vijay Singh', 'date': '6 hours ago', 'amount': 850, 'type': 'sale'},
      {'title': 'Labor', 'name': 'Rajesh Kumar', 'date': '8 hours ago', 'amount': 600, 'type': 'labor'},
      {'title': 'Sale', 'name': 'Prakash Sharma', 'date': '1 day ago', 'amount': 1800, 'type': 'sale'},
    ];

    final transaction = transactions[index];
    final isPaid = index % 2 == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getTransactionColor(transaction['type'] as String).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getTransactionIcon(transaction['type'] as String),
              color: _getTransactionColor(transaction['type'] as String),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      transaction['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPaid ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPaid ? 'Paid' : 'Pending',
                        style: TextStyle(
                          color: isPaid ? Colors.green : Colors.orange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  transaction['name'] as String,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                Text(
                  transaction['date'] as String,
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '₹${transaction['amount']}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _downloadReport,
                icon: const Icon(Icons.download),
                label: const Text('Download PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _shareReport,
                icon: const Icon(Icons.share),
                label: const Text('Share Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBrown,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _exportToExcel,
            icon: Icon(Icons.table_chart, color: AppTheme.primaryGreen),
            label: Text('Export to Excel', style: TextStyle(color: AppTheme.primaryGreen)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: BorderSide(color: AppTheme.primaryGreen),
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  List<FlSpot> _generateChartSpots() {
    final chartData = currentData['chartData'] as List;
    return List.generate(
      chartData.length,
          (index) => FlSpot(index.toDouble(), chartData[index]['sales'].toDouble()),
    );
  }

  Color _getTransactionColor(String type) {
    switch (type) {
      case 'sale': return Colors.green;
      case 'payment': return Colors.blue;
      case 'labor': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _getTransactionIcon(String type) {
    switch (type) {
      case 'sale': return Icons.point_of_sale;
      case 'payment': return Icons.payment;
      case 'labor': return Icons.work;
      default: return Icons.receipt;
    }
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }

  String _getLastUpdated() {
    return 'just now';
  }

  void _showDateRangePicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Date Range'),
        content: const Text('Custom date range picker will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _downloadReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.download, color: Colors.white),
            const SizedBox(width: 8),
            Text('Downloading ${_selectedPeriod.toLowerCase()} report...'),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // Open downloaded file
          },
        ),
      ),
    );

    // Simulate download progress
    Future.delayed(const Duration(seconds: 2), () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Report downloaded successfully!'),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  void _shareReport() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Share Report',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareOption(Icons.email, 'Email', Colors.blue),
                _buildShareOption(Icons.message, 'WhatsApp', Colors.green),
                _buildShareOption(Icons.link, 'Copy Link', Colors.orange),
                _buildShareOption(Icons.print, 'Print', Colors.grey),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sharing via $label...'),
            backgroundColor: color,
          ),
        );
      },
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _exportToExcel() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(Icons.table_chart, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            const Text('Export to Excel'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select data to include:'),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: const Text('Sales Summary'),
              value: true,
              onChanged: null,
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Transaction Details'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Payment Dues'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Product Performance'),
              value: false,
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
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.file_download, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Excel file exported successfully!'),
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
}
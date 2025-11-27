import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({Key? key}) : super(key: key);

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  SimpleFarmer? _selectedFarmer;
  final List<SaleItem> _saleItems = [];
  double _totalAmount = 0.0;
  bool _isSaving = false;

  final List<SimpleFarmer> _farmers = [
    SimpleFarmer(id: '1', name: 'Ramesh Kumar', mobileNumber: '9876543210'),
    SimpleFarmer(id: '2', name: 'Suresh Patil', mobileNumber: '9876543211'),
    SimpleFarmer(id: '3', name: 'Vijay Singh', mobileNumber: '9876543212'),
    SimpleFarmer(id: '4', name: 'Krishna Patil', mobileNumber: '9876543213'),
    SimpleFarmer(id: '5', name: 'Ganesh Jadhav', mobileNumber: '9876543214'),
  ];

  final List<String> _commonItems = [
    'Tomato', 'Onion', 'Potato', 'Cabbage', 'Cauliflower',
    'Carrot', 'Beans', 'Peas', 'Spinach', 'Brinjal',
    'Okra', 'Cucumber', 'Capsicum', 'Radish', 'Beetroot'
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
    _addNewItem();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _addNewItem() {
    setState(() {
      _saleItems.add(SaleItem(
        name: '',
        quantity: 0,
        rate: 0,
        unit: 'kg',
      ));
    });
  }

  void _removeItem(int index) {
    if (_saleItems.length > 1) {
      setState(() {
        _saleItems.removeAt(index);
        _calculateTotal();
      });
    }
  }

  void _calculateTotal() {
    setState(() {
      _totalAmount = _saleItems.fold(0.0, (sum, item) => sum + item.amount);
    });
  }

  void _updateItem(int index, {String? name, double? quantity, double? rate, String? unit}) {
    setState(() {
      final item = _saleItems[index];
      _saleItems[index] = SaleItem(
        name: name ?? item.name,
        quantity: quantity ?? item.quantity,
        rate: rate ?? item.rate,
        unit: unit ?? item.unit,
      );
      _calculateTotal();
    });
  }

  Future<void> _saveSale() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedFarmer == null) {
      _showSnackBar('Please select a farmer', Colors.red);
      return;
    }

    if (_saleItems.isEmpty || _saleItems.every((item) => item.name.isEmpty)) {
      _showSnackBar('Please add at least one item', Colors.red);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSaving = false;
    });

    _showReceiptDialog();
  }

  void _showReceiptDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            const Text('Sale Recorded Successfully!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Farmer: ${_selectedFarmer!.name}'),
            Text('Items: ${_saleItems.where((item) => item.name.isNotEmpty).length}'),
            Text(
              'Total: ₹${_totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            const Text('What would you like to do next?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Home'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _generateReceipt();
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Generate PDF'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
          ),
        ],
      ),
    );
  }

  void _generateReceipt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.picture_as_pdf, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Generate Receipt'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              title: const Text('Include Farmer Details'),
              value: true,
              onChanged: null,
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Include Item Details'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Include Total Amount'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Include Date & Time'),
              value: true,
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
              _showSnackBar('Receipt PDF generated successfully!', AppTheme.primaryGreen);
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.pop(context);
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Generate PDF'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Sale Entry', style: TextStyle(fontWeight: FontWeight.bold)),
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
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              _showHelpDialog();
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sale Info Card
                        _buildSaleInfoCard(),
                        const SizedBox(height: 20),

                        // Select Farmer Card
                        _buildFarmerSelectionCard(),
                        const SizedBox(height: 20),

                        // Sale Items Section
                        _buildSaleItemsSection(),
                      ],
                    ),
                  ),
                ),

                // Bottom Section with Total and Actions
                _buildBottomSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaleInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, Colors.blue[100]!],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.receipt_long, color: Colors.blue[700], size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'New Sale Entry',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Date: ${DateTime.now().toString().substring(0, 10)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Time: ${TimeOfDay.now().format(context)}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFarmerSelectionCard() {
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
              Icon(Icons.person, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              const Text(
                'Select Farmer',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(' *', style: TextStyle(color: Colors.red)),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<SimpleFarmer>(
            value: _selectedFarmer,
            decoration: InputDecoration(
              hintText: 'Choose farmer from list',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: Icon(Icons.search, color: AppTheme.primaryGreen),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            items: _farmers.map((farmer) {
              return DropdownMenuItem<SimpleFarmer>(
                value: farmer,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farmer.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      farmer.mobileNumber,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (farmer) {
              setState(() => _selectedFarmer = farmer);
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a farmer';
              }
              return null;
            },
          ),
          if (_selectedFarmer != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Selected: ${_selectedFarmer!.name}',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSaleItemsSection() {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.shopping_cart, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  const Text(
                    'Sale Items',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ElevatedButton.icon(
                  onPressed: _addNewItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Item'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Items List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _saleItems.length,
            itemBuilder: (context, index) {
              return _buildSaleItemCard(index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSaleItemCard(int index) {
    final item = _saleItems[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Item ${index + 1}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const Spacer(),
              if (_saleItems.length > 1)
                IconButton(
                  onPressed: () => _removeItem(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Remove Item',
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Item Name Dropdown
          const Text('Item Name *', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: item.name.isEmpty ? null : item.name,
            decoration: InputDecoration(
              hintText: 'Select item',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: _commonItems.map((itemName) {
              return DropdownMenuItem<String>(
                value: itemName,
                child: Text(itemName),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _updateItem(index, name: value);
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select an item';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Quantity, Unit, and Rate Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quantity *', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '0',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onChanged: (value) {
                        final quantity = double.tryParse(value) ?? 0;
                        _updateItem(index, quantity: quantity);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty || double.tryParse(value) == null || double.parse(value) <= 0) {
                          return 'Enter valid qty';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Unit', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: item.unit,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'kg', child: Text('Kg')),
                        DropdownMenuItem(value: 'tonnes', child: Text('Tonnes')),
                        DropdownMenuItem(value: 'quintal', child: Text('Quintal')),
                        DropdownMenuItem(value: 'bags', child: Text('Bags')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateItem(index, unit: value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rate *', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '₹0',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      onChanged: (value) {
                        final rate = double.tryParse(value) ?? 0;
                        _updateItem(index, rate: rate);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty || double.tryParse(value) == null || double.parse(value) <= 0) {
                          return 'Enter rate';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (item.amount > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.calculate, color: AppTheme.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Amount: ₹${item.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Total Amount Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryGreen.withOpacity(0.1), AppTheme.primaryGreen.withOpacity(0.05)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      '${_saleItems.where((item) => item.name.isNotEmpty).length} items',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Text(
                  '₹${_totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Save Sale Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveSale,
              icon: _isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.save_rounded),
              label: Text(_isSaving ? 'Saving Sale...' : 'Save Sale Entry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.help_outline, color: Colors.blue),
            const SizedBox(width: 8),
            const Text('How to Add Sale'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpStep('1', 'Select farmer from dropdown'),
            _buildHelpStep('2', 'Choose item name from list'),
            _buildHelpStep('3', 'Enter quantity and rate'),
            _buildHelpStep('4', 'Add more items if needed'),
            _buildHelpStep('5', 'Review total and save'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

// Simple Models for the screen
class SimpleFarmer {
  final String id;
  final String name;
  final String mobileNumber;

  SimpleFarmer({
    required this.id,
    required this.name,
    required this.mobileNumber,
  });
}

class SaleItem {
  final String name;
  final double quantity;
  final double rate;
  final String unit;

  SaleItem({
    required this.name,
    required this.quantity,
    required this.rate,
    required this.unit,
  });

  double get amount => quantity * rate;
}
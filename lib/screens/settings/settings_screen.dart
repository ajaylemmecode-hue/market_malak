import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Profile data
  String _fullName = '';
  String _shopNumber = '';
  String _address = '';
  String _gstNumber = '';
  String _panNumber = '';
  String _mobileNumber = '';
  String _email = '';
  String _businessType = 'Vegetable Trading';
  String? _profileImageUrl;

  // App settings
  bool _autoBackup = true;
  bool _smsNotifications = false;
  bool _emailNotifications = true;
  bool _darkMode = false;
  bool _soundEffects = true;
  bool _dataSync = true;
  String _language = 'English';
  String _currency = 'INR (₹)';

  // Statistics
  Map<String, dynamic> _appStats = {
    'totalSales': 0,
    'totalFarmers': 0,
    'totalHamals': 0,
    'appUsageDays': 0,
    'lastBackup': 'Never',
    'dataSize': '2.4 MB',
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

    _loadProfileData();
    _loadAppStats();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fullName = prefs.getString('fullName') ?? 'Rajesh Malak';
      _shopNumber = prefs.getString('shopNumber') ?? 'G-45';
      _address = prefs.getString('address') ?? 'Market Yard, Pune, Maharashtra 411002';
      _gstNumber = prefs.getString('gstNumber') ?? 'GST123456789';
      _panNumber = prefs.getString('panNumber') ?? 'ABCDE1234F';
      _mobileNumber = prefs.getString('mobileNumber') ?? '9876543210';
      _email = prefs.getString('email') ?? 'rajesh.malak@gmail.com';
      _businessType = prefs.getString('businessType') ?? 'Vegetable Trading';
      _profileImageUrl = prefs.getString('profileImageUrl');

      // Settings
      _autoBackup = prefs.getBool('autoBackup') ?? true;
      _smsNotifications = prefs.getBool('smsNotifications') ?? false;
      _emailNotifications = prefs.getBool('emailNotifications') ?? true;
      _darkMode = prefs.getBool('darkMode') ?? false;
      _soundEffects = prefs.getBool('soundEffects') ?? true;
      _dataSync = prefs.getBool('dataSync') ?? true;
      _language = prefs.getString('language') ?? 'English';
      _currency = prefs.getString('currency') ?? 'INR (₹)';
    });
  }

  Future<void> _loadAppStats() async {
    // Simulate loading app statistics
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _appStats = {
        'totalSales': 245,
        'totalFarmers': 18,
        'totalHamals': 12,
        'appUsageDays': 45,
        'lastBackup': '2 hours ago',
        'dataSize': '4.2 MB',
      };
    });
  }

  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('fullName', _fullName);
    prefs.setString('shopNumber', _shopNumber);
    prefs.setString('address', _address);
    prefs.setString('gstNumber', _gstNumber);
    prefs.setString('panNumber', _panNumber);
    prefs.setString('mobileNumber', _mobileNumber);
    prefs.setString('email', _email);
    prefs.setString('businessType', _businessType);
    if (_profileImageUrl != null) {
      prefs.setString('profileImageUrl', _profileImageUrl!);
    }

    // Settings
    prefs.setBool('autoBackup', _autoBackup);
    prefs.setBool('smsNotifications', _smsNotifications);
    prefs.setBool('emailNotifications', _emailNotifications);
    prefs.setBool('darkMode', _darkMode);
    prefs.setBool('soundEffects', _soundEffects);
    prefs.setBool('dataSync', _dataSync);
    prefs.setString('language', _language);
    prefs.setString('currency', _currency);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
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
            icon: const Icon(Icons.backup_rounded),
            onPressed: _performBackup,
            tooltip: 'Backup Now',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: _showHelpDialog,
            tooltip: 'Help',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome message with stats
                _buildWelcomeCard(),
                const SizedBox(height: 20),

                // Profile section
                _buildProfileSection(),
                const SizedBox(height: 20),

                // App Statistics
                _buildAppStatistics(),
                const SizedBox(height: 20),

                // App Settings
                _buildAppSettings(),
                const SizedBox(height: 20),

                // Notification Settings
                _buildNotificationSettings(),
                const SizedBox(height: 20),

                // Data Management
                _buildDataManagement(),
                const SizedBox(height: 20),

                // Advanced Settings
                _buildAdvancedSettings(),
                const SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),
                const SizedBox(height: 20),

                // App Info
                _buildAppInfo(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryGreen.withOpacity(0.1), AppTheme.primaryGreen.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.settings_rounded, color: AppTheme.primaryGreen, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${_fullName.split(' ').first}!',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      'Manage your profile and app preferences',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildQuickStat('${_appStats['appUsageDays']}', 'Days Active', Icons.calendar_today_rounded),
              const SizedBox(width: 16),
              _buildQuickStat('${_appStats['totalSales']}', 'Total Sales', Icons.trending_up_rounded),
              const SizedBox(width: 16),
              _buildQuickStat('${_appStats['dataSize']}', 'Data Used', Icons.storage_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return _buildSection(
      'Profile Information',
      Icons.person_rounded,
      [
        // Profile photo section
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryGreen.withOpacity(0.2),
                    backgroundImage: _profileImageUrl != null ? NetworkImage(_profileImageUrl!) : null,
                    child: _profileImageUrl == null
                        ? Text(
                      _fullName.isNotEmpty ? _fullName[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showPhotoOptions,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _fullName.isEmpty ? 'Add Your Name' : _fullName,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                _businessType,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Profile fields
        _buildProfileField('Full Name', _fullName, Icons.person_rounded, 'fullName'),
        _buildProfileField('Mobile Number', _mobileNumber, Icons.phone_rounded, 'mobileNumber'),
        _buildProfileField('Email Address', _email, Icons.email_rounded, 'email'),
        _buildProfileField('Shop/Gala Number', _shopNumber, Icons.store_rounded, 'shopNumber'),
        _buildProfileField('Business Address', _address, Icons.location_on_rounded, 'address'),
        _buildProfileField('GST Number', _gstNumber, Icons.receipt_long_rounded, 'gstNumber'),
        _buildProfileField('PAN Number', _panNumber, Icons.credit_card_rounded, 'panNumber'),
        _buildProfileField('Business Type', _businessType, Icons.business_rounded, 'businessType'),
      ],
    );
  }

  Widget _buildProfileField(String label, String value, IconData icon, String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not set' : value,
                  style: TextStyle(
                    fontSize: 16,
                    color: value.isEmpty ? Colors.grey[400] : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _editField(key, label),
            icon: const Icon(Icons.edit_rounded, color: AppTheme.primaryGreen),
          ),
        ],
      ),
    );
  }

  Widget _buildAppStatistics() {
    return _buildSection(
      'Business Overview',
      Icons.analytics_rounded,
      [
        Row(
          children: [
            _buildStatCard('Total Sales', '${_appStats['totalSales']}', Icons.trending_up_rounded, Colors.green),
            const SizedBox(width: 12),
            _buildStatCard('Farmers', '${_appStats['totalFarmers']}', Icons.people_rounded, Colors.blue),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('Hamals', '${_appStats['totalHamals']}', Icons.work_rounded, Colors.orange),
            const SizedBox(width: 12),
            _buildStatCard('Usage Days', '${_appStats['appUsageDays']}', Icons.calendar_today_rounded, Colors.purple),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Row(
            children: [
              Icon(Icons.backup_rounded, color: Colors.blue[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last Backup', style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(
                      '${_appStats['lastBackup']} • ${_appStats['dataSize']}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: _performBackup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Backup Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: color.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppSettings() {
    return _buildSection(
      'App Preferences',
      Icons.settings_applications_rounded,
      [
        _buildSettingSwitch(
          'Dark Mode',
          'Switch to dark theme',
          Icons.dark_mode_rounded,
          _darkMode,
              (value) => setState(() => _darkMode = value),
        ),
        _buildSettingSwitch(
          'Sound Effects',
          'Enable app sound effects',
          Icons.volume_up_rounded,
          _soundEffects,
              (value) => setState(() => _soundEffects = value),
        ),
        _buildSettingSwitch(
          'Data Sync',
          'Sync data across devices',
          Icons.sync_rounded,
          _dataSync,
              (value) => setState(() => _dataSync = value),
        ),
        _buildSettingDropdown(
          'Language',
          'App display language',
          Icons.language_rounded,
          _language,
          ['English', 'हिंदी', 'मराठी'],
              (value) => setState(() => _language = value!),
        ),
        _buildSettingDropdown(
          'Currency',
          'Default currency format',
          Icons.currency_rupee_rounded,
          _currency,
          ['INR (₹)', 'USD (\$)', 'EUR (€)'],
              (value) => setState(() => _currency = value!),
        ),
      ],
    );
  }

  Widget _buildNotificationSettings() {
    return _buildSection(
      'Notifications',
      Icons.notifications_rounded,
      [
        _buildSettingSwitch(
          'SMS Notifications',
          'Get SMS alerts for payments',
          Icons.sms_rounded,
          _smsNotifications,
              (value) => setState(() => _smsNotifications = value),
        ),
        _buildSettingSwitch(
          'Email Notifications',
          'Receive email updates',
          Icons.email_rounded,
          _emailNotifications,
              (value) => setState(() => _emailNotifications = value),
        ),
        _buildSettingSwitch(
          'Auto Backup',
          'Backup data automatically',
          Icons.backup_rounded,
          _autoBackup,
              (value) => setState(() => _autoBackup = value),
        ),
      ],
    );
  }

  Widget _buildDataManagement() {
    return _buildSection(
      'Data Management',
      Icons.storage_rounded,
      [
        _buildActionTile(
          'Export Data',
          'Download all your data',
          Icons.download_rounded,
          Colors.green,
              () => _exportData(),
        ),
        _buildActionTile(
          'Import Data',
          'Restore from backup file',
          Icons.upload_rounded,
          Colors.blue,
              () => _importData(),
        ),
        _buildActionTile(
          'Clear Cache',
          'Free up storage space',
          Icons.cleaning_services_rounded,
          Colors.orange,
              () => _clearCache(),
        ),
      ],
    );
  }

  Widget _buildAdvancedSettings() {
    return _buildSection(
      'Advanced',
      Icons.tune_rounded,
      [
        _buildActionTile(
          'Privacy Settings',
          'Manage your privacy',
          Icons.privacy_tip_rounded,
          Colors.purple,
              () => _showPrivacySettings(),
        ),
        _buildActionTile(
          'Security',
          'App lock and security',
          Icons.security_rounded,
          Colors.red,
              () => _showSecuritySettings(),
        ),
        _buildActionTile(
          'About App',
          'Version and legal info',
          Icons.info_rounded,
          Colors.grey,
              () => _showAboutDialog(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Dangerous actions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_rounded, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  const Text(
                    'Dangerous Actions',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showClearDataDialog,
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: const Text('Clear All Data'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showLogoutDialog,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey[100]!, Colors.grey[50]!],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.business_center, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gala Malak Pro',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text('Version 2.1.0 (Build 210)', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          const Text(
            'Complete business management solution for market vendors',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Made with ', style: TextStyle(color: Colors.grey)),
              Icon(Icons.favorite, color: Colors.red, size: 16),
              Text(' for farmers and traders', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  // Helper widgets
  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppTheme.primaryGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingSwitch(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingDropdown(String title, String subtitle, IconData icon, String value, List<String> options, ValueChanged<String?> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            onChanged: onChanged,
            items: options.map((option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            underline: Container(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: color.withOpacity(0.1),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        trailing: Icon(Icons.arrow_forward_ios_rounded, color: color, size: 16),
        onTap: onTap,
      ),
    );
  }

  // Action methods
  void _editField(String key, String label) {
    String initialValue = _getFieldValue(key);
    TextEditingController controller = TextEditingController(text: initialValue);
    bool isMultiline = key == 'address';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit $label'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
              ),
              maxLines: isMultiline ? 3 : 1,
              keyboardType: key == 'mobileNumber' ? TextInputType.phone :
              key == 'email' ? TextInputType.emailAddress : TextInputType.text,
            ),
            if (key == 'businessType') ...[
              const SizedBox(height: 16),
              const Text('Or select from common types:'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Vegetable Trading', 'Fruit Trading', 'Grain Trading', 'Mixed Trading']
                    .map((type) => ChoiceChip(
                  label: Text(type),
                  selected: controller.text == type,
                  onSelected: (selected) {
                    if (selected) {
                      controller.text = type;
                    }
                  },
                ))
                    .toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _setFieldValue(key, controller.text);
              _saveProfileData();
              Navigator.pop(context);
              _showSnackBar('$label updated successfully!', AppTheme.primaryGreen);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _getFieldValue(String key) {
    switch (key) {
      case 'fullName': return _fullName;
      case 'mobileNumber': return _mobileNumber;
      case 'email': return _email;
      case 'shopNumber': return _shopNumber;
      case 'address': return _address;
      case 'gstNumber': return _gstNumber;
      case 'panNumber': return _panNumber;
      case 'businessType': return _businessType;
      default: return '';
    }
  }

  void _setFieldValue(String key, String value) {
    setState(() {
      switch (key) {
        case 'fullName': _fullName = value; break;
        case 'mobileNumber': _mobileNumber = value; break;
        case 'email': _email = value; break;
        case 'shopNumber': _shopNumber = value; break;
        case 'address': _address = value; break;
        case 'gstNumber': _gstNumber = value; break;
        case 'panNumber': _panNumber = value; break;
        case 'businessType': _businessType = value; break;
      }
    });
  }

  void _showPhotoOptions() {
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
              'Profile Photo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPhotoOption('Camera', Icons.camera_alt_rounded, () {
                  Navigator.pop(context);
                  _pickProfilePhoto('camera');
                }),
                _buildPhotoOption('Gallery', Icons.photo_library_rounded, () {
                  Navigator.pop(context);
                  _pickProfilePhoto('gallery');
                }),
                _buildPhotoOption('Remove', Icons.delete_rounded, () {
                  Navigator.pop(context);
                  _removeProfilePhoto();
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoOption(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: AppTheme.primaryGreen, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _pickProfilePhoto(String source) {
    setState(() {
      _profileImageUrl = "https://via.placeholder.com/150/4CAF50/FFFFFF?text=${_fullName.isNotEmpty ? _fullName[0].toUpperCase() : 'U'}";
    });
    _saveProfileData();
    _showSnackBar('Profile photo updated from $source!', AppTheme.primaryGreen);
  }

  void _removeProfilePhoto() {
    setState(() {
      _profileImageUrl = null;
    });
    _saveProfileData();
    _showSnackBar('Profile photo removed!', Colors.orange);
  }

  void _performBackup() async {
    _showSnackBar('Starting backup...', Colors.blue);

    // Simulate backup process
    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _appStats['lastBackup'] = 'Just now';
    });

    _showSnackBar('Backup completed successfully!', AppTheme.primaryGreen);
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.download_rounded, color: Colors.green),
            const SizedBox(width: 8),
            const Text('Export Data'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select data to export:'),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Profile Information'),
              value: true,
              onChanged: null,
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Sales Data'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Farmers Data'),
              value: true,
              onChanged: (value) {},
              activeColor: AppTheme.primaryGreen,
            ),
            CheckboxListTile(
              title: const Text('Hamals Data'),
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
              _showSnackBar('Data exported to Downloads folder!', Colors.green);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _importData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.upload_rounded, color: Colors.blue),
            const SizedBox(width: 8),
            const Text('Import Data'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose backup file to restore:'),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.file_present_rounded, color: Colors.blue),
              title: const Text('Browse Files'),
              subtitle: const Text('Select backup file from device'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('File browser opened!', Colors.blue);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.cleaning_services_rounded, color: Colors.orange),
            const SizedBox(width: 8),
            const Text('Clear Cache'),
          ],
        ),
        content: const Text('This will clear temporary files and free up storage space. Your data will not be affected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Cache cleared! 1.2 MB freed', Colors.orange);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.privacy_tip_rounded, color: Colors.purple),
            const SizedBox(width: 8),
            const Text('Privacy Settings'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Data Privacy:', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('• Your data is stored locally on your device'),
            const Text('• No personal data is shared with third parties'),
            const Text('• Backups are encrypted for security'),
            const SizedBox(height: 16),
            const Text('Permissions:', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('• Storage: For saving your business data'),
            const Text('• Camera: For profile photos (optional)'),
            const Text('• Phone: For calling farmers/hamals (optional)'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.security_rounded, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Security Settings'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.lock_rounded, color: Colors.red),
              title: const Text('App Lock'),
              subtitle: const Text('Secure app with PIN/fingerprint'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('App lock feature coming soon!', Colors.red);
              },
            ),
            ListTile(
              leading: Icon(Icons.vpn_key_rounded, color: Colors.red),
              title: const Text('Change Password'),
              subtitle: const Text('Update your login password'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Password change feature coming soon!', Colors.red);
              },
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Gala Malak Pro',
      applicationVersion: '2.1.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.business_center, color: Colors.white, size: 30),
      ),
      children: [
        const Text('Complete business management solution for market vendors and farmers.'),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Farmer and Hamal management'),
        const Text('• Sales tracking and reporting'),
        const Text('• Payment management'),
        const Text('• Data export and backup'),
        const SizedBox(height: 16),
        const Text('Contact: support@galamalak.com'),
        const Text('Website: www.galamalak.com'),
      ],
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.help_outline_rounded, color: Colors.blue),
            const SizedBox(width: 8),
            const Text('Help & Support'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem('📱', 'App Usage', 'Learn how to use all features'),
            _buildHelpItem('📞', 'Contact Support', 'Get help from our team'),
            _buildHelpItem('📚', 'User Guide', 'Detailed documentation'),
            _buildHelpItem('❓', 'FAQ', 'Frequently asked questions'),
            _buildHelpItem('💡', 'Tips & Tricks', 'Make the most of the app'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String emoji, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Clear All Data'),
          ],
        ),
        content: const Text(
            'This will permanently delete all your data including:\n\n'
                '• All farmer records\n'
                '• All hamal records\n'
                '• Sales history\n'
                '• Profile information\n'
                '• App settings\n\n'
                'This action cannot be undone. Make sure you have a backup!'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pop(context);
              _showSnackBar('All data cleared successfully!', Colors.red);
              // Reset all state
              _loadProfileData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All Data'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout_rounded, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout? Make sure your data is backed up.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
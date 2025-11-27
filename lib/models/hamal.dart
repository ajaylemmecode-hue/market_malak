class Hamal {
  final String id;
  String name;
  String mobileNumber;
  String? address;
  double dueAmount;
  double totalEarnings;
  int workDays;
  double rating;
  bool isActive;
  String joinDate;
  List<WorkEntry> recentWork;

  Hamal({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.address,
    required this.dueAmount,
    required this.totalEarnings,
    required this.workDays,
    required this.rating,
    required this.isActive,
    required this.joinDate,
    required this.recentWork,
  });
}

// Enhanced WorkEntry model
class WorkEntry {
  final String type;
  final int hours;
  final double amount;
  final String? date;

  WorkEntry({
    required this.type,
    required this.hours,
    required this.amount,
    this.date,
  });
}
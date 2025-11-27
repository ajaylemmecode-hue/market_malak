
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
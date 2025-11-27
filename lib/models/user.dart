class User {
  final String id;
  final String fullName;
  final String mobileNumber;
  final String galaNumber;
  final String? address;
  final String? gstNumber;
  final String? panNumber;

  User({
    required this.id,
    required this.fullName,
    required this.mobileNumber,
    required this.galaNumber,
    this.address,
    this.gstNumber,
    this.panNumber,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'mobileNumber': mobileNumber,
    'galaNumber': galaNumber,
    'address': address,
    'gstNumber': gstNumber,
    'panNumber': panNumber,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    fullName: json['fullName'],
    mobileNumber: json['mobileNumber'],
    galaNumber: json['galaNumber'],
    address: json['address'],
    gstNumber: json['gstNumber'],
    panNumber: json['panNumber'],
  );
}
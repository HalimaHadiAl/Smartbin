class SmartBin {
  int? id;
  String binIdentifier;

  SmartBin({
    this.id,
    required this.binIdentifier,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bin_identifier': binIdentifier,
    };
  }

  factory SmartBin.fromMap(Map<String, dynamic> map) {
    return SmartBin(
      id: map['id'],
      binIdentifier: map['bin_identifier'] ?? '',
    );
  }
}
enum PrinterConnectionType { bluetooth, usb }

class SavedPrinter {
  const SavedPrinter({
    required this.type,
    required this.name,
    this.macAddress,
    this.vendorId,
    this.productId,
  });

  final PrinterConnectionType type;
  final String name;
  final String? macAddress;
  final int? vendorId;
  final int? productId;

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'name': name,
      'macAddress': macAddress,
      'vendorId': vendorId,
      'productId': productId,
    };
  }

  factory SavedPrinter.fromJson(Map<String, dynamic> json) {
    return SavedPrinter(
      type: PrinterConnectionType.values.firstWhere(
        (value) => value.name == json['type'],
        orElse: () => PrinterConnectionType.bluetooth,
      ),
      name: json['name'] as String? ?? 'Printer',
      macAddress: json['macAddress'] as String?,
      vendorId: json['vendorId'] as int?,
      productId: json['productId'] as int?,
    );
  }
}

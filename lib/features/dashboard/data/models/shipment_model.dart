enum ShipmentStatus { shipped, inTransit, delayed, outOfDelivery, delivered, cancelled }

class ShipmentModel {
  final String id;
  final String trackingId;
  final String customerName;
  final String customerEmail;
  final String pickup;
  final String departurePort;
  final String arrivalPort;
  final DateTime date;
  final ShipmentStatus status;

  const ShipmentModel({
    required this.id,
    required this.trackingId,
    required this.customerName,
    required this.customerEmail,
    required this.pickup,
    required this.departurePort,
    required this.arrivalPort,
    required this.date,
    required this.status,
  });

  static List<ShipmentModel> mock() {
    const names = ['Goodwill James', 'Rizki Putra', 'Andi Wijaya', 'Citra Dewi', 'Fajar Nugroho'];
    const routes = [
      ['Kawasaki City, Cla...', 'Apapa International', 'Asaba Airport'],
      ['Fukoria, Airport', 'Heathrow Airport', 'Asaba Airport'],
      ['Jakarta, ID', 'Tanjung Priok Port', 'Semarang Port'],
      ['Bandung, ID', 'Husein Sastranegara', 'Juanda Airport'],
    ];
    final statuses = ShipmentStatus.values;

    return List.generate(38, (i) {
      final r = routes[i % routes.length];
      final n = names[i % names.length];
      return ShipmentModel(
        id: 'shp_$i',
        trackingId: '#${201238 + i}',
        customerName: n,
        customerEmail: '${n.split(' ').first.toLowerCase()}@mail.com',
        pickup: r[0],
        departurePort: r[1],
        arrivalPort: r[2],
        date: DateTime(2026, 7, 1).subtract(Duration(hours: i * 6)),
        status: statuses[i % statuses.length],
      );
    });
  }
}
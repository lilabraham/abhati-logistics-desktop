enum FleetStatus { active, maintenance, standby }

class FleetModel {
  final String id;
  final String vehicleCode;
  final String vehicleType;
  final String driverName;
  final String driverPhone;
  final String route;
  final FleetStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FleetModel({
    required this.id,
    required this.vehicleCode,
    required this.vehicleType,
    required this.driverName,
    required this.driverPhone,
    required this.route,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  static List<FleetModel> mock() {
    final now = DateTime.now();
    return [
      FleetModel(id: '1', vehicleCode: 'AB-12', vehicleType: 'Box Truck', driverName: 'Rizki Putra', driverPhone: '0812-1111-2222', route: 'Jakarta → Bandung', status: FleetStatus.active, createdAt: now.subtract(const Duration(days: 180)), updatedAt: now.subtract(const Duration(minutes: 12))),
      FleetModel(id: '2', vehicleCode: 'AB-08', vehicleType: 'Container', driverName: 'Andi Wijaya', driverPhone: '0812-2222-3333', route: '-', status: FleetStatus.maintenance, createdAt: now.subtract(const Duration(days: 340)), updatedAt: now.subtract(const Duration(hours: 3))),
      FleetModel(id: '3', vehicleCode: 'AB-44', vehicleType: 'Pickup', driverName: 'Budi Santoso', driverPhone: '0812-3333-4444', route: '-', status: FleetStatus.standby, createdAt: now.subtract(const Duration(days: 95)), updatedAt: now.subtract(const Duration(hours: 1))),
      FleetModel(id: '4', vehicleCode: 'AB-19', vehicleType: 'Box Truck', driverName: 'Citra Dewi', driverPhone: '0812-4444-5555', route: 'Semarang → Surabaya', status: FleetStatus.active, createdAt: now.subtract(const Duration(days: 210)), updatedAt: now.subtract(const Duration(minutes: 40))),
      FleetModel(id: '5', vehicleCode: 'AB-27', vehicleType: 'Container', driverName: 'Fajar Nugroho', driverPhone: '0812-5555-6666', route: 'Jakarta → Yogyakarta', status: FleetStatus.active, createdAt: now.subtract(const Duration(days: 60)), updatedAt: now.subtract(const Duration(minutes: 5))),
      FleetModel(id: '6', vehicleCode: 'AB-33', vehicleType: 'Box Truck', driverName: 'Dewi Lestari', driverPhone: '0812-6666-7777', route: '-', status: FleetStatus.standby, createdAt: now.subtract(const Duration(days: 400)), updatedAt: now.subtract(const Duration(hours: 5))),
      FleetModel(id: '7', vehicleCode: 'AB-51', vehicleType: 'Pickup', driverName: 'Eko Prasetyo', driverPhone: '0812-7777-8888', route: 'Bandung → Jakarta', status: FleetStatus.active, createdAt: now.subtract(const Duration(days: 150)), updatedAt: now.subtract(const Duration(minutes: 25))),
      FleetModel(id: '8', vehicleCode: 'AB-60', vehicleType: 'Container', driverName: 'Gita Ramadhani', driverPhone: '0812-8888-9999', route: '-', status: FleetStatus.maintenance, createdAt: now.subtract(const Duration(days: 30)), updatedAt: now.subtract(const Duration(hours: 8))),
    ];
  }
}
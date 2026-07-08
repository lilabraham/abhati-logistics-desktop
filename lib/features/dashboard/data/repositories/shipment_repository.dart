import '../models/shipment_model.dart';

abstract class ShipmentRepository {
  Future<List<ShipmentModel>> fetchAll();
  Future<void> delete(String id);
// TODO(api): Future<ShipmentModel> create(ShipmentModel s);
// TODO(api): Future<ShipmentModel> update(ShipmentModel s);
}

class MockShipmentRepository implements ShipmentRepository {
  @override
  Future<List<ShipmentModel>> fetchAll() async {
    return ShipmentModel.mock()..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> delete(String id) async {
    // no-op — View tetap handle removal lokal sampai API tersedia
  }
}
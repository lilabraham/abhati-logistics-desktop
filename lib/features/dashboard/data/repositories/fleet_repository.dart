import '../models/fleet_model.dart';

abstract class FleetRepository {
  Future<List<FleetModel>> fetchAll();
// TODO(api): Future<void> updateStatus(String id, FleetStatus status);
}

class MockFleetRepository implements FleetRepository {
  @override
  Future<List<FleetModel>> fetchAll() async => FleetModel.mock();
}
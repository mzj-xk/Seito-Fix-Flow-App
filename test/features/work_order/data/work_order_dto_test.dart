import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/data/dto/work_order_dto.dart';

void main() {
  test('maps assignee fields into the domain entity', () {
    final entity = WorkOrderDto.fromJson({
      'id': 'wo-1',
      'jobNo': 'WO-2026-001',
      'customerName': 'Cafe de Coral',
      'contactName': 'Mr. Chan',
      'contactPhone': '+852 9123 4567',
      'address': 'Central Plaza',
      'status': 'pending',
      'serviceType': 'onSite',
      'priority': 'normal',
      'scheduledAt': '2026-12-08T10:30:00.000Z',
      'summary': 'Printer jams',
      'assigneeId': 'u-1',
      'assigneeEmployeeCode': '0088001',
      'assigneeName': 'Mike Mai',
    }).toEntity();

    expect(entity.assigneeId, 'u-1');
    expect(entity.assigneeEmployeeCode, '0088001');
    expect(entity.assigneeName, 'Mike Mai');
  });
}

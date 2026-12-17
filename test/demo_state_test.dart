import 'package:flutter_test/flutter_test.dart';
import 'package:surplus_serve/demo/demo_data.dart';

void main() {
  test('demo tallies stay in sync for both sides', () {
    final state = DemoState();

    expect(state.postedCount, 5);
    expect(state.acceptedCount, 2);
    expect(state.deliveredCount, 1);
    expect(state.pendingCount, 3);
    expect(state.isBalanced, isTrue);

    state.addDonation(
      foodName: 'Test meals',
      quantity: '10 servings',
      expiry: 'Today',
      locationName: 'Indiranagar',
    );
    expect(state.postedCount, 6);
    expect(state.pendingCount, 4);

    final newest = state.donations.first;
    state.acceptDonation(newest.id);
    expect(state.acceptedCount, 3);
    expect(state.pendingCount, 3);

    state.deliverDonation(newest.id);
    expect(state.deliveredCount, 2);
    expect(state.isBalanced, isTrue);
  });

  test('role switching does not change shared data', () {
    final state = DemoState();
    final before = state.postedCount;
    state.setRole(DemoRole.receiver);
    expect(state.role, DemoRole.receiver);
    expect(state.postedCount, before);
  });
}

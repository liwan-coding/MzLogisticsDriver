import '../../../shared/models/trip.dart';
import '../../../shared/models/trip_status.dart';
import '../../../shared/models/truck.dart';

/// Temporary preview trips for the الرحلات page when the API list is empty.
/// Removed automatically once real trips arrive. IDs are in a reserved range
/// so taps never open a live trip detail.
const int kSampleTripIdMin = 900001;

bool isSampleTrip(Trip trip) => trip.id >= kSampleTripIdMin;

List<Trip> sampleHomeTrips() {
  final now = DateTime.now().toUtc();
  String iso(DateTime value) => value.toIso8601String();

  return [
    Trip(
      id: 900001,
      reference: 'TRP-SAMPLE-2401',
      status: TripStatus.inTransit,
      pickupCity: 'مسقط',
      pickupAddress: 'ميناء السلطان قابوس',
      deliveryCity: 'صحار',
      deliveryAddress: 'المنطقة الحرة',
      scheduledDepartureAt: iso(now.subtract(const Duration(hours: 2))),
      assignedAt: iso(now.subtract(const Duration(hours: 5))),
      truck: const Truck(id: 9001, plateNumber: 'أ 12345'),
    ),
    Trip(
      id: 900002,
      reference: 'TRP-SAMPLE-2402',
      status: TripStatus.assigned,
      pickupCity: 'صلالة',
      pickupAddress: 'ميناء صلالة',
      deliveryCity: 'مسقط',
      deliveryAddress: 'رسيل الصناعية',
      scheduledDepartureAt: iso(now.add(const Duration(hours: 6))),
      assignedAt: iso(now.subtract(const Duration(hours: 1))),
      truck: const Truck(id: 9002, plateNumber: 'ب 67890'),
    ),
    Trip(
      id: 900003,
      reference: 'TRP-SAMPLE-2403',
      status: TripStatus.assigned,
      pickupCity: 'نزوى',
      pickupAddress: 'المنطقة الصناعية',
      deliveryCity: 'الدقم',
      deliveryAddress: 'ميناء الدقم',
      scheduledDepartureAt: iso(now.add(const Duration(days: 1))),
      assignedAt: iso(now.subtract(const Duration(minutes: 40))),
      truck: const Truck(id: 9003, plateNumber: 'ج 11223'),
    ),
  ];
}

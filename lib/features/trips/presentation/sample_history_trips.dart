import '../../../shared/models/trip.dart';
import '../../../shared/models/trip_status.dart';
import '../../../shared/models/truck.dart';
import 'sample_trips.dart';

/// Temporary trips for السجل when the API list is empty.
List<Trip> sampleHistoryTrips() {
  final now = DateTime.now().toUtc();
  String iso(DateTime value) => value.toIso8601String();

  return [
    Trip(
      id: 900100,
      reference: 'TRP-SAMPLE-H100',
      status: TripStatus.inTransit,
      pickupCity: 'مسقط',
      pickupAddress: 'ميناء السلطان قابوس',
      deliveryCity: 'نزوى',
      deliveryAddress: 'المنطقة الصناعية',
      scheduledDepartureAt: iso(now.subtract(const Duration(hours: 3))),
      assignedAt: iso(now.subtract(const Duration(hours: 5))),
      truck: const Truck(id: 9100, plateNumber: '99001 D'),
    ),
    Trip(
      id: 900101,
      reference: 'TRP-SAMPLE-H101',
      status: TripStatus.delivered,
      pickupCity: 'مسقط',
      pickupAddress: 'رسيل الصناعية',
      deliveryCity: 'صحار',
      deliveryAddress: 'المنطقة الحرة',
      scheduledDepartureAt: iso(now.subtract(const Duration(days: 2))),
      assignedAt: iso(now.subtract(const Duration(days: 2, hours: 3))),
      truck: const Truck(id: 9101, plateNumber: '44556 A'),
    ),
    Trip(
      id: 900102,
      reference: 'TRP-SAMPLE-H102',
      status: TripStatus.delivered,
      pickupCity: 'نزوى',
      pickupAddress: 'المنطقة الصناعية',
      deliveryCity: 'مسقط',
      deliveryAddress: 'الغبرة',
      scheduledDepartureAt: iso(now.subtract(const Duration(days: 4))),
      assignedAt: iso(now.subtract(const Duration(days: 4, hours: 2))),
      truck: const Truck(id: 9102, plateNumber: '77889 B'),
    ),
    Trip(
      id: 900103,
      reference: 'TRP-SAMPLE-H103',
      status: TripStatus.cancelled,
      pickupCity: 'صلالة',
      pickupAddress: 'ميناء صلالة',
      deliveryCity: 'الدقم',
      deliveryAddress: 'ميناء الدقم',
      scheduledDepartureAt: iso(now.subtract(const Duration(days: 6))),
      assignedAt: iso(now.subtract(const Duration(days: 6, hours: 1))),
      truck: const Truck(id: 9103, plateNumber: '33445 J'),
    ),
  ];
}

bool isSampleHistoryTrip(Trip trip) => isSampleTrip(trip);

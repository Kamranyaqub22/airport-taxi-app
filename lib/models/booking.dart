import 'package:hive/hive.dart';

enum BookingStatus { pending, confirmed, inProgress, completed, cancelled }

enum VehicleType {
  saloon,
  estate,
  executive,
  peopleCarrier,
  execPeopleCarrier,
  minibus8,
  minibus16,
}

extension VehicleTypeExtension on VehicleType {
  String get displayName {
    switch (this) {
      case VehicleType.saloon:
        return 'Saloon';
      case VehicleType.estate:
        return 'Estate';
      case VehicleType.executive:
        return 'Executive';
      case VehicleType.peopleCarrier:
        return 'People Carrier';
      case VehicleType.execPeopleCarrier:
        return 'Executive People Carrier';
      case VehicleType.minibus8:
        return 'Minibus (8 pax)';
      case VehicleType.minibus16:
        return 'Minibus (16 pax)';
    }
  }

  int get maxPassengers {
    switch (this) {
      case VehicleType.saloon:
        return 4;
      case VehicleType.estate:
        return 4;
      case VehicleType.executive:
        return 4;
      case VehicleType.peopleCarrier:
        return 6;
      case VehicleType.execPeopleCarrier:
        return 6;
      case VehicleType.minibus8:
        return 8;
      case VehicleType.minibus16:
        return 16;
    }
  }

  int get maxLuggage {
    switch (this) {
      case VehicleType.saloon:
        return 2;
      case VehicleType.estate:
        return 4;
      case VehicleType.executive:
        return 2;
      case VehicleType.peopleCarrier:
        return 5;
      case VehicleType.execPeopleCarrier:
        return 5;
      case VehicleType.minibus8:
        return 8;
      case VehicleType.minibus16:
        return 16;
    }
  }

  String get iconAsset {
    switch (this) {
      case VehicleType.saloon:
        return 'assets/icons/car_saloon.png';
      case VehicleType.estate:
        return 'assets/icons/car_estate.png';
      case VehicleType.executive:
        return 'assets/icons/car_executive.png';
      case VehicleType.peopleCarrier:
        return 'assets/icons/car_people_carrier.png';
      case VehicleType.execPeopleCarrier:
        return 'assets/icons/car_exec_pc.png';
      case VehicleType.minibus8:
        return 'assets/icons/car_minibus.png';
      case VehicleType.minibus16:
        return 'assets/icons/car_minibus16.png';
    }
  }
}

@HiveType(typeId: 0)
class Booking extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String pickupAddress;

  @HiveField(2)
  String destinationAddress;

  @HiveField(3)
  double pickupLat;

  @HiveField(4)
  double pickupLng;

  @HiveField(5)
  double destinationLat;

  @HiveField(6)
  double destinationLng;

  @HiveField(7)
  DateTime pickupDate;

  @HiveField(8)
  int passengers;

  @HiveField(9)
  int luggage;

  @HiveField(10)
  String vehicleType; // stored as string for Hive compatibility

  @HiveField(11)
  double fare;

  @HiveField(12)
  double distanceMiles;

  @HiveField(13)
  String passengerName;

  @HiveField(14)
  String passengerEmail;

  @HiveField(15)
  String passengerPhone;

  @HiveField(16)
  String flightNumber;

  @HiveField(17)
  bool meetGreet;

  @HiveField(18)
  bool childSeat;

  @HiveField(19)
  String status; // stored as string for Hive compatibility

  @HiveField(20)
  DateTime createdAt;

  @HiveField(21)
  String? driverName;

  @HiveField(22)
  String? driverPhone;

  @HiveField(23)
  String? driverLicensePlate;

  @HiveField(24)
  double? driverLat;

  @HiveField(25)
  double? driverLng;

  @HiveField(26)
  String? stripePaymentIntentId;

  Booking({
    required this.id,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.pickupDate,
    required this.passengers,
    required this.luggage,
    required this.vehicleType,
    required this.fare,
    required this.distanceMiles,
    this.passengerName = '',
    this.passengerEmail = '',
    this.passengerPhone = '',
    this.flightNumber = '',
    this.meetGreet = false,
    this.childSeat = false,
    this.status = 'pending',
    DateTime? createdAt,
    this.driverName,
    this.driverPhone,
    this.driverLicensePlate,
    this.driverLat,
    this.driverLng,
    this.stripePaymentIntentId,
  }) : createdAt = createdAt ?? DateTime.now();

  Booking copyWith({
    String? passengerName,
    String? passengerEmail,
    String? passengerPhone,
    String? flightNumber,
    bool? meetGreet,
    bool? childSeat,
    int? luggage,
    String? status,
    String? driverName,
    String? driverPhone,
    String? driverLicensePlate,
    double? driverLat,
    double? driverLng,
    String? stripePaymentIntentId,
  }) {
    return Booking(
      id: id,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      pickupDate: pickupDate,
      passengers: passengers,
      luggage: luggage ?? this.luggage,
      vehicleType: vehicleType,
      fare: fare,
      distanceMiles: distanceMiles,
      passengerName: passengerName ?? this.passengerName,
      passengerEmail: passengerEmail ?? this.passengerEmail,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      flightNumber: flightNumber ?? this.flightNumber,
      meetGreet: meetGreet ?? this.meetGreet,
      childSeat: childSeat ?? this.childSeat,
      status: status ?? this.status,
      createdAt: createdAt,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      driverLicensePlate: driverLicensePlate ?? this.driverLicensePlate,
      driverLat: driverLat ?? this.driverLat,
      driverLng: driverLng ?? this.driverLng,
      stripePaymentIntentId:
          stripePaymentIntentId ?? this.stripePaymentIntentId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pickupAddress': pickupAddress,
        'destinationAddress': destinationAddress,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'destinationLat': destinationLat,
        'destinationLng': destinationLng,
        'pickupDate': pickupDate.toIso8601String(),
        'passengers': passengers,
        'luggage': luggage,
        'vehicleType': vehicleType,
        'fare': fare,
        'distanceMiles': distanceMiles,
        'passengerName': passengerName,
        'passengerEmail': passengerEmail,
        'passengerPhone': passengerPhone,
        'flightNumber': flightNumber,
        'meetGreet': meetGreet,
        'childSeat': childSeat,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'],
        pickupAddress: json['pickupAddress'],
        destinationAddress: json['destinationAddress'],
        pickupLat: (json['pickupLat'] as num).toDouble(),
        pickupLng: (json['pickupLng'] as num).toDouble(),
        destinationLat: (json['destinationLat'] as num).toDouble(),
        destinationLng: (json['destinationLng'] as num).toDouble(),
        pickupDate: DateTime.parse(json['pickupDate']),
        passengers: json['passengers'],
        luggage: json['luggage'] ?? 0,
        vehicleType: json['vehicleType'],
        fare: (json['fare'] as num).toDouble(),
        distanceMiles: (json['distanceMiles'] as num).toDouble(),
        passengerName: json['passengerName'] ?? '',
        passengerEmail: json['passengerEmail'] ?? '',
        passengerPhone: json['passengerPhone'] ?? '',
        flightNumber: json['flightNumber'] ?? '',
        meetGreet: json['meetGreet'] ?? false,
        childSeat: json['childSeat'] ?? false,
        status: json['status'] ?? 'pending',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
        driverName: json['driverName'],
        driverPhone: json['driverPhone'],
        driverLicensePlate: json['driverLicensePlate'],
        driverLat: json['driverLat'] != null
            ? (json['driverLat'] as num).toDouble()
            : null,
        driverLng: json['driverLng'] != null
            ? (json['driverLng'] as num).toDouble()
            : null,
        stripePaymentIntentId: json['stripePaymentIntentId'],
      );
}

// Hive adapter (run: flutter packages pub run build_runner build)
class BookingAdapter extends TypeAdapter<Booking> {
  @override
  final typeId = 0;

  @override
  Booking read(BinaryReader reader) {
    return Booking(
      id: reader.readString(),
      pickupAddress: reader.readString(),
      destinationAddress: reader.readString(),
      pickupLat: reader.readDouble(),
      pickupLng: reader.readDouble(),
      destinationLat: reader.readDouble(),
      destinationLng: reader.readDouble(),
      pickupDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      passengers: reader.readInt(),
      luggage: reader.readInt(),
      vehicleType: reader.readString(),
      fare: reader.readDouble(),
      distanceMiles: reader.readDouble(),
      passengerName: reader.readString(),
      passengerEmail: reader.readString(),
      passengerPhone: reader.readString(),
      flightNumber: reader.readString(),
      meetGreet: reader.readBool(),
      childSeat: reader.readBool(),
      status: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, Booking obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.pickupAddress);
    writer.writeString(obj.destinationAddress);
    writer.writeDouble(obj.pickupLat);
    writer.writeDouble(obj.pickupLng);
    writer.writeDouble(obj.destinationLat);
    writer.writeDouble(obj.destinationLng);
    writer.writeInt(obj.pickupDate.millisecondsSinceEpoch);
    writer.writeInt(obj.passengers);
    writer.writeInt(obj.luggage);
    writer.writeString(obj.vehicleType);
    writer.writeDouble(obj.fare);
    writer.writeDouble(obj.distanceMiles);
    writer.writeString(obj.passengerName);
    writer.writeString(obj.passengerEmail);
    writer.writeString(obj.passengerPhone);
    writer.writeString(obj.flightNumber);
    writer.writeBool(obj.meetGreet);
    writer.writeBool(obj.childSeat);
    writer.writeString(obj.status);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

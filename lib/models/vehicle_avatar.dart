import 'package:flutter/material.dart';

enum VehicleBodyType {
  defaultPerson,
  sedan,
  hatchback,
  suv,
  sports,
  truck,
  van,
  motorcycle,
  electric,
}

extension VehicleBodyTypeX on VehicleBodyType {
  String get id => name;

  String get labelTr {
    switch (this) {
      case VehicleBodyType.defaultPerson:
        return 'Klasik';
      case VehicleBodyType.sedan:
        return 'Sedan';
      case VehicleBodyType.hatchback:
        return 'Hatchback';
      case VehicleBodyType.suv:
        return 'Jip / SUV';
      case VehicleBodyType.sports:
        return 'Spor Araba';
      case VehicleBodyType.truck:
        return 'Kamyon';
      case VehicleBodyType.van:
        return 'Minibüs / Van';
      case VehicleBodyType.motorcycle:
        return 'Motosiklet';
      case VehicleBodyType.electric:
        return 'Elektrikli';
    }
  }

  IconData get icon {
    switch (this) {
      case VehicleBodyType.defaultPerson:
        return Icons.person;
      case VehicleBodyType.sedan:
        return Icons.directions_car_filled;
      case VehicleBodyType.hatchback:
        return Icons.time_to_leave;
      case VehicleBodyType.suv:
        return Icons.directions_car;
      case VehicleBodyType.sports:
        return Icons.sports_score;
      case VehicleBodyType.truck:
        return Icons.local_shipping;
      case VehicleBodyType.van:
        return Icons.airport_shuttle;
      case VehicleBodyType.motorcycle:
        return Icons.two_wheeler;
      case VehicleBodyType.electric:
        return Icons.electric_car;
    }
  }

  Color get color {
    switch (this) {
      case VehicleBodyType.defaultPerson:
        return const Color(0xFF0A36D9);
      case VehicleBodyType.sedan:
        return const Color(0xFF1E50F2);
      case VehicleBodyType.hatchback:
        return const Color(0xFF0284C7);
      case VehicleBodyType.suv:
        return const Color(0xFF0F766E);
      case VehicleBodyType.sports:
        return const Color(0xFFE11D48);
      case VehicleBodyType.truck:
        return const Color(0xFFD97706);
      case VehicleBodyType.van:
        return const Color(0xFF4F46E5);
      case VehicleBodyType.motorcycle:
        return const Color(0xFF7C3AED);
      case VehicleBodyType.electric:
        return const Color(0xFF059669);
    }
  }

  static VehicleBodyType fromId(String? raw) {
    if (raw == null || raw.isEmpty) return VehicleBodyType.sedan;
    for (final value in VehicleBodyType.values) {
      if (value.name == raw) return value;
    }
    return VehicleBodyType.sedan;
  }
}

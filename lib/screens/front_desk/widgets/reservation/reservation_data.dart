
class Room {
  final String no;
  final String type;
  final int rate;
  final int floor;
  final int capacity;
  final List<String> amenities;
  final String imageAsset;
  final String description;

  const Room({
    required this.no,
    required this.type,
    required this.rate,
    required this.floor,
    required this.capacity,
    required this.amenities,
    required this.imageAsset,
    required this.description,
  });
}

List<Room> getDefaultRooms() {
  return [
    const Room(
      no: '101',
      type: 'Standard',
      rate: 4000,
      floor: 1,
      capacity: 2,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge'],
      imageAsset: 'assets/rooms/standard_101.jpg',
      description: 'Cozy standard room with city view',
    ),
    const Room(
      no: '102',
      type: 'Standard',
      rate: 4000,
      floor: 1,
      capacity: 2,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge'],
      imageAsset: 'assets/rooms/standard_102.jpg',
      description: 'Standard room near elevator',
    ),
    const Room(
      no: '103',
      type: 'Standard',
      rate: 4000,
      floor: 1,
      capacity: 2,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge'],
      imageAsset: 'assets/rooms/standard_103.jpg',
      description: 'Quiet standard room',
    ),
    const Room(
      no: '104',
      type: 'Deluxe',
      rate: 5000,
      floor: 1,
      capacity: 3,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge', 'Bathtub', 'Work Desk'],
      imageAsset: 'assets/rooms/deluxe_104.jpg',
      description: 'Spacious deluxe with bathtub',
    ),
    const Room(
      no: '105',
      type: 'Deluxe',
      rate: 5000,
      floor: 1,
      capacity: 3,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge', 'Bathtub', 'Work Desk'],
      imageAsset: 'assets/rooms/deluxe_105.jpg',
      description: 'Deluxe room with work area',
    ),
    const Room(
      no: '106',
      type: 'Deluxe',
      rate: 5000,
      floor: 1,
      capacity: 3,
      amenities: ['WiFi', 'AC', 'TV', 'Mini Fridge', 'Bathtub', 'Work Desk'],
      imageAsset: 'assets/rooms/deluxe_106.jpg',
      description: 'Corner deluxe room',
    ),
    const Room(
      no: '201',
      type: 'Suite',
      rate: 7000,
      floor: 2,
      capacity: 4,
      amenities: [
        'WiFi',
        'AC',
        'TV',
        'Mini Fridge',
        'Bathtub',
        'Work Desk',
        'Living Area',
        'Balcony'
      ],
      imageAsset: 'assets/rooms/suite_201.jpg',
      description: 'Luxury suite with living area',
    ),
    const Room(
      no: '202',
      type: 'Suite',
      rate: 7000,
      floor: 2,
      capacity: 4,
      amenities: [
        'WiFi',
        'AC',
        'TV',
        'Mini Fridge',
        'Bathtub',
        'Work Desk',
        'Living Area',
        'Balcony'
      ],
      imageAsset: 'assets/rooms/suite_202.jpg',
      description: 'Executive suite with balcony',
    ),
    const Room(
      no: '301',
      type: 'Premium',
      rate: 6000,
      floor: 3,
      capacity: 2,
      amenities: [
        'WiFi',
        'AC',
        'TV',
        'Mini Fridge',
        'Bathtub',
        'Work Desk',
        'Premium View',
        'Coffee Machine'
      ],
      imageAsset: 'assets/rooms/premium_301.jpg',
      description: 'Premium room with best view',
    ),
    const Room(
      no: '302',
      type: 'Premium',
      rate: 6000,
      floor: 3,
      capacity: 2,
      amenities: [
        'WiFi',
        'AC',
        'TV',
        'Mini Fridge',
        'Bathtub',
        'Work Desk',
        'Premium View',
        'Coffee Machine'
      ],
      imageAsset: 'assets/rooms/premium_302.jpg',
      description: 'Premium corner room',
    ),
  ];
}

class Guest {
  final String name;
  final String phone;
  final String email;
  final String idProof;
  final String idNumber;
  final String guestType;
  final bool isVip;
  final int stayCount;

  const Guest({
    required this.name,
    required this.phone,
    required this.email,
    required this.idProof,
    required this.idNumber,
    required this.guestType,
    required this.isVip,
    required this.stayCount,
  });
}

Map<String, Guest> getDefaultGuestDB() {
  return {
    '9876543210': const Guest(
      name: 'Rahul Mehta',
      phone: '9876543210',
      email: 'rahul.mehta@gmail.com',
      idProof: 'Aadhaar Card',
      idNumber: '1234 5678 9012',
      guestType: 'Individual',
      isVip: false,
      stayCount: 3,
    ),
    '9811122233': const Guest(
      name: 'Priya Sharma',
      phone: '9811122233',
      email: 'priya.sharma@yahoo.com',
      idProof: 'Passport',
      idNumber: 'AB1234567',
      guestType: 'Corporate',
      isVip: true,
      stayCount: 12,
    ),
    '9988776655': const Guest(
      name: 'Amit Patel',
      phone: '9988776655',
      email: 'amit.patel@company.com',
      idProof: 'Driving License',
      idNumber: 'DL-MH14-20200012345',
      guestType: 'Corporate',
      isVip: false,
      stayCount: 7,
    ),
  };
}
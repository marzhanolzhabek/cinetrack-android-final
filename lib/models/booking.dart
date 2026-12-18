class Booking {
  Booking({
    required this.id, required this.title, required List<String> seats,
    required this.time, required this.price, this.showId = 0,
    this.cinema = 'CineTrack Central', this.date = '', this.customer = 'Guest',
  }) : seats = List.unmodifiable(seats);
  final String id, title, time, cinema, date, customer;
  final int showId;
  final List<String> seats;
  final double price;
  double get total => price * seats.length;

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String, title: json['title'] as String,
    seats: List<String>.from(json['seats'] as List), time: json['time'] as String,
    price: (json['price'] as num).toDouble(),
    showId: (json['showId'] as num?)?.toInt() ?? 0,
    cinema: json['cinema'] as String? ?? 'CineTrack Central',
    date: json['date'] as String? ?? '', customer: json['customer'] as String? ?? 'Guest',
  );
  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'seats': seats, 'time': time, 'price': price,
    'showId': showId, 'cinema': cinema, 'date': date, 'customer': customer,
  };
}

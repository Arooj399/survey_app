class SurveyModel {
  int? id;
  final String name;
  final String email;
  final double rating;
  final String serviceType;
  final String feedback;
  final DateTime timestamp;

  SurveyModel({
    this.id,
    required this.name,
    required this.email,
    required this.rating,
    required this.serviceType,
    required this.feedback,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'rating': rating,
      'serviceType': serviceType,
      'feedback': feedback,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory SurveyModel.fromMap(Map<String, dynamic> map) {
    return SurveyModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      rating: map['rating'],
      serviceType: map['serviceType'],
      feedback: map['feedback'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
    );
  }
}
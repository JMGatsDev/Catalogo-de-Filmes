class WatchProviderModel {
  final String name;
  final String logo;

  WatchProviderModel({required this.name, required this.logo});

  Map<String, dynamic> toMap() => {'name': name, 'logo': logo};

  factory WatchProviderModel.fromMap(Map<String, dynamic> map) {
    return WatchProviderModel(
      name: map['provider_name'] ?? '',
      logo: 'https://image.tmdb.org/t/p/w92${map['logo_path']}',
    );
  }
}

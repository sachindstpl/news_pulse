class CacheMetadataModel {
  final String key;
  final DateTime timeStamp;

  const CacheMetadataModel({
    required this.key,
    required this.timeStamp
});

  Map<String, dynamic> toDatabaseMap() {
    return {
      'key' : key,
      'timestamp' : timeStamp.millisecondsSinceEpoch
    };
  }

  factory CacheMetadataModel.fromDatabaseMap(
      Map<String, dynamic> map
      ) {
    return CacheMetadataModel(
        key: map['key'] as String,
        timeStamp: DateTime.fromMillisecondsSinceEpoch(
          map['timestamp'] as int
        )
    );
  }
}